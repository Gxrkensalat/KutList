// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2026 KutList contributors

#include "materiallist.h"
#include "optimizer.h"

#include <QTest>

using namespace KutList;

class MaterialListTest : public QObject
{
    Q_OBJECT

private Q_SLOTS:
    void empty()
    {
        QVERIFY(materialList(Project(), Solution()).empty());
    }

    void countsPerStockRow()
    {
        Project p;
        p.sheets.resize(3);
        p.sheets[0].price = 50;
        p.sheets[2].price = 20.5;
        p.linearStock.resize(1);
        p.linearStock[0].price = 3;
        Solution s;
        // Sheet 1 is not used; an index outside the project is ignored.
        for (int index : {2, 0, 2, 7, 2}) {
            SheetLayout layout;
            layout.stockIndex = index;
            s.sheets.push_back(layout);
        }
        s.bars.resize(2);
        s.bars[0].stockIndex = s.bars[1].stockIndex = 0;

        const std::vector<MaterialItem> expected = {
            {MaterialItem::Kind::Sheet, 0, 1, 0, 50, 50},
            {MaterialItem::Kind::Sheet, 2, 3, 0, 20.5, 61.5},
            {MaterialItem::Kind::Bar, 0, 2, 0, 3, 6},
        };
        QVERIFY(materialList(p, s) == expected);
    }

    void matchesStatistics()
    {
        Project p;
        p.options.timeLimitMs = 0;
        p.options.randomRuns = 20;
        p.options.generations = 2;
        EdgeBand band;
        band.id = QStringLiteral("abs");
        band.pricePerMetre = 2;
        p.edgeBands.push_back(band);
        StockSheet sheet;
        sheet.length = fromMillimetres(1000);
        sheet.width = fromMillimetres(1000);
        sheet.quantity = 0; // unlimited
        sheet.price = 30;
        p.sheets.push_back(sheet);
        Part part;
        part.length = fromMillimetres(900);
        part.width = fromMillimetres(600);
        part.quantity = 3;
        part.edges[EdgeL1] = band.id;
        p.parts.push_back(part);

        const Solution s = Optimizer::optimize(p);
        const auto list = materialList(p, s);
        QCOMPARE(list.size(), size_t(2));
        QCOMPARE(list[0].count, 3);
        QCOMPARE(list[0].cost, s.stats.materialCost);
        QCOMPARE(list[1].kind, MaterialItem::Kind::EdgeBand);
        QCOMPARE(list[1].length, fromMillimetres(2700));
        QCOMPARE(list[1].cost, s.stats.edgeBandCost);
    }
};

QTEST_GUILESS_MAIN(MaterialListTest)
#include "materiallisttest.moc"
