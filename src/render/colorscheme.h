// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

#pragma once

/// Fill colours of the parts in the plan. The values are stored in the
/// settings, so only append new ones.
enum class ColorScheme {
    Standard, ///< office chart colours, one per part
    Basic, ///< strong primary colours, one per part
    Muted, ///< soft, greyed colours, one per part
    Pastel, ///< light colours, one per part (saves ink)
    Vivid, ///< fully saturated colours, one per part
    Material, ///< one pastel hue per material
};

constexpr int ColorSchemeCount = 6;

/// The scheme for a stored number, Standard if it is unknown.
constexpr ColorScheme colorSchemeFromInt(int value)
{
    return value >= 0 && value < ColorSchemeCount ? ColorScheme(value) : ColorScheme::Standard;
}
