//! Shared terminal design system for my CLI tools.
//!
//! Compiled from hug, hippo and ula: pastel truecolor, hand-rolled ANSI,
//! monochrome dingbats, rounded cards. No dependencies - copy this file to
//! `src/ui.rs`, add `mod ui;`, and use it.
//!
//! ```ignore
//! use crate::ui::{self, glyph, dim, paint, LAVENDER, MINT, PINK};
//! ```
#![allow(dead_code)] // a template: trim what a project doesn't use

use std::io::IsTerminal;
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::OnceLock;

const RESET: &str = "\x1b[0m";

/// Inner horizontal padding used inside cards.
pub const PAD: usize = 2;

// ------------------------------------------------------------------ palette

pub const PINK: (u8, u8, u8) = (255, 143, 171);
pub const LAVENDER: (u8, u8, u8) = (196, 181, 253);
pub const MINT: (u8, u8, u8) = (168, 230, 207);
pub const BUTTER: (u8, u8, u8) = (255, 232, 163);
pub const RED: (u8, u8, u8) = (255, 99, 99);

// ------------------------------------------------------------------- glyphs

/// Unicode text symbols (dingbats), not emoji: monochrome, single-width-ish,
/// and they take the terminal color.
pub mod glyph {
    pub const HEART: &str = "♡";
    pub const HEART_FILLED: &str = "♥";
    pub const QUOTE: &str = "❝";
    pub const FLOWER: &str = "❀";
    pub const RESOURCE: &str = "☙";
    pub const PENCIL: &str = "✎";
    pub const MOON: &str = "☾";
    pub const STAR: &str = "★";
    pub const STAR_OPEN: &str = "☆";
    pub const SPARK: &str = "✧";
    pub const CHECK: &str = "✓";
    pub const CROSS: &str = "✖";
    pub const DOT: &str = "·";
}

// -------------------------------------------------------------------- color

static DISABLED: AtomicBool = AtomicBool::new(false);

/// Turn color off for the rest of the process (`--no-color`).
/// Call it before the first `color()`/`paint()` use.
pub fn disable() {
    DISABLED.store(true, Ordering::Relaxed);
}

fn rgb(color: (u8, u8, u8)) -> String {
    format!("\x1b[38;2;{};{};{}m", color.0, color.1, color.2)
}

fn supports_color() -> bool {
    if DISABLED.load(Ordering::Relaxed) {
        return false;
    }
    if std::env::var_os("NO_COLOR").is_some() {
        return false;
    }
    if std::env::var("TERM").is_ok_and(|term| term == "dumb") {
        return false;
    }
    std::io::stdout().is_terminal()
}

pub fn color() -> bool {
    static ENABLED: OnceLock<bool> = OnceLock::new();
    *ENABLED.get_or_init(supports_color)
}

// --------------------------------------------------------------------- text

pub fn paint(text: &str, color: (u8, u8, u8)) -> String {
    if self::color() {
        format!("{}{text}{RESET}", rgb(color))
    } else {
        text.to_string()
    }
}

pub fn dim(text: &str) -> String {
    if color() {
        format!("\x1b[2m{text}{RESET}")
    } else {
        text.to_string()
    }
}

pub fn bold(text: &str) -> String {
    if color() {
        format!("\x1b[1m{text}{RESET}")
    } else {
        text.to_string()
    }
}

/// Softly blend one color into another across the characters of `text`.
pub fn gradient(text: &str, from: (u8, u8, u8), to: (u8, u8, u8)) -> String {
    if !color() {
        return text.to_string();
    }
    let chars: Vec<char> = text.chars().collect();
    let span = chars.len().saturating_sub(1).max(1) as f32;
    let mut out = String::new();
    for (i, ch) in chars.iter().enumerate() {
        let t = i as f32 / span;
        let mix = |a: u8, b: u8| (a as f32 + (b as f32 - a as f32) * t).round() as u8;
        out.push_str(&format!(
            "\x1b[38;2;{};{};{}m{ch}",
            mix(from.0, to.0),
            mix(from.1, to.1),
            mix(from.2, to.2)
        ));
    }
    out.push_str(RESET);
    out
}

// ------------------------------------------------------------------- layout

/// Terminal width from `$COLUMNS`, falling back to 80.
pub fn terminal_width() -> usize {
    std::env::var("COLUMNS")
        .ok()
        .and_then(|value| value.parse().ok())
        .unwrap_or(80)
}

/// Soft word wrap. Words longer than `width` stay on their own line.
pub fn wrap(text: &str, width: usize) -> Vec<String> {
    let mut lines = Vec::new();
    let mut line = String::new();
    for word in text.split_whitespace() {
        let len = line.chars().count();
        let word_len = word.chars().count();
        if len > 0 && len + 1 + word_len > width {
            lines.push(std::mem::take(&mut line));
        }
        if !line.is_empty() {
            line.push(' ');
        }
        line.push_str(word);
    }
    if !line.is_empty() {
        lines.push(line);
    }
    lines
}

/// A horizontal rule of `width` dim dashes.
pub fn rule(width: usize) -> String {
    dim(&"─".repeat(width))
}

/// ` symbol label` - a section header with the symbol painted and the label bold.
pub fn section(symbol: &str, label: &str) {
    println!(" {} {}", paint(symbol, PINK), bold(label));
}

/// An indented dim aside.
pub fn note(message: &str) {
    println!("  {}", dim(message));
}

/// An indented error, `✖` in red; continuation lines stay aligned.
pub fn error(message: &str) {
    for (i, line) in message.lines().enumerate() {
        if i == 0 {
            eprintln!("  {} {}", paint(glyph::CROSS, RED), line);
        } else {
            eprintln!("    {line}");
        }
    }
}

// --------------------------------------------------------------------- card

/// Top border of a rounded card: a painted label on the left, a dim one on
/// the right, dashes in between.
pub fn card_top(width: usize, left: &str, right: &str) -> String {
    let fill = width.saturating_sub(2 + left.chars().count() + right.chars().count());
    format!(
        "╭{}{}{}╮",
        paint(left, PINK),
        "─".repeat(fill),
        dim(right)
    )
}

/// One card row: `PAD` columns of padding on each side.
pub fn card_row(width: usize, text: &str) -> String {
    let padding = width.saturating_sub(PAD + 2 + text.chars().count());
    format!("│{}{text}{}│", " ".repeat(PAD), " ".repeat(padding))
}

/// A card row flushed right (signatures, counts, hints).
pub fn card_row_right(width: usize, visible: &str, styled: &str) -> String {
    let padding = width.saturating_sub(PAD + 2 + visible.chars().count());
    format!("│{}{styled}{}│", " ".repeat(padding), " ".repeat(PAD))
}

/// Bottom border of a rounded card.
pub fn card_bottom(width: usize) -> String {
    format!("╰{}╯", "─".repeat(width.saturating_sub(2)))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn card_rows_fill_the_width() {
        for width in [24, 40, 66] {
            assert_eq!(card_row(width, "hello").chars().count(), width);
            assert_eq!(card_row_right(width, "-- me", "-- me").chars().count(), width);
            assert_eq!(card_top(width, "─ x ", " y ").chars().count(), width);
            assert_eq!(card_bottom(width).chars().count(), width);
        }
    }

    #[test]
    fn wraps_on_word_boundaries() {
        assert_eq!(wrap("aaaa bbbb cccc dddd", 10), vec!["aaaa bbbb", "cccc dddd"]);
        assert_eq!(wrap("short", 40), vec!["short"]);
        assert_eq!(wrap("", 40), Vec::<String>::new());
    }

    #[test]
    fn plain_text_without_a_terminal() {
        // cargo test captures stdout, so no escape codes are expected
        assert_eq!(paint("hi", PINK), "hi");
        assert_eq!(dim("hi"), "hi");
    }
}
