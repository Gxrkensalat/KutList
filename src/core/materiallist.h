// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

#pragma once

#include "kutlistcore_export.h"
#include "project.h"
#include "solution.h"

#include <vector>

namespace KutList
{

/// One line of the material needed for a cutting plan.
struct MaterialItem {
    enum class Kind {
        Sheet, ///< index refers to Project::sheets
        Bar, ///< index refers to Project::linearStock
        EdgeBand, ///< index refers to Project::edgeBands
    };
    Kind kind = Kind::Sheet;
    int index = -1;
    int count = 0; ///< number of sheets or bars; 0 for edge bands
    Length length = 0; ///< edge bands: total length (finished part sizes, without overhang)
    double price = 0.0; ///< per piece or per metre, 0 = not set
    double cost = 0.0;

    bool operator==(const MaterialItem &) const = default;
};

/// All sheets, bars and edge bands that a solution uses, each kind in the
/// order of the project tables. The quantity in stock is not subtracted.
KUTLISTCORE_EXPORT std::vector<MaterialItem> materialList(const Project &project, const Solution &solution);

} // namespace KutList
