// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

#pragma once

#include <cstddef>
#include <cstdint>
#include <random>
#include <utility>
#include <vector>

namespace KutList
{

/// Shuffles the values. Unlike std::shuffle, whose algorithm is up to the
/// standard library, the same seed gives the same order on every platform.
template<typename T>
void shuffle(std::vector<T> &values, std::mt19937 &rng)
{
    for (std::size_t i = values.size(); i > 1; --i) {
        const auto j = std::size_t((std::uint64_t(rng()) * i) >> 32);
        std::swap(values[i - 1], values[j]);
    }
}

} // namespace KutList
