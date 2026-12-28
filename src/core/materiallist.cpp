// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

#include "materiallist.h"

#include <map>

namespace KutList
{

std::vector<MaterialItem> materialList(const Project &project, const Solution &solution)
{
    using Kind = MaterialItem::Kind;
    std::vector<MaterialItem> list;

    auto addPieces = [&list](Kind kind, const auto &layouts, const auto &stock) {
        std::map<int, int> used; // stock index -> count
        for (const auto &layout : layouts) {
            if (layout.stockIndex >= 0 && layout.stockIndex < int(stock.size())) {
                ++used[layout.stockIndex];
            }
        }
        for (const auto &[index, count] : used) {
            const double price = stock[size_t(index)].price;
            list.push_back({kind, index, count, 0, price, count * price});
        }
    };
    addPieces(Kind::Sheet, solution.sheets, project.sheets);
    addPieces(Kind::Bar, solution.bars, project.linearStock);

    for (size_t i = 0; i < project.edgeBands.size(); ++i) {
        const EdgeBand &band = project.edgeBands[i];
        const auto it = solution.stats.edgeBandLength.find(band.id);
        if (it != solution.stats.edgeBandLength.end() && it->second > 0) {
            list.push_back({Kind::EdgeBand, int(i), 0, it->second, band.pricePerMetre, double(it->second) / 1e4 * band.pricePerMetre});
        }
    }
    return list;
}

} // namespace KutList
