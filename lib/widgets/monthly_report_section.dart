import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../models/transaction_model.dart';

class MonthlyReportSection extends StatefulWidget {
  final List<FinanceTransaction> transactions;

  const MonthlyReportSection({super.key, required this.transactions});

  @override
  State<MonthlyReportSection> createState() => _MonthlyReportSectionState();
}

class _MonthlyReportSectionState extends State<MonthlyReportSection> {
  final List<Color> chartColors = const [
    Color(0xFF087F6E),
    Color(0xFF3D91D1),
    Color(0xFFF2A541),
    Color(0xFF9B72CF),
    Color(0xFFE56B6F),
    Color(0xFF59B89B),
    Color(0xFF68758A),
  ];

  late DateTime selectedMonth;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    selectedMonth = DateTime(now.year, now.month);
  }

  String rupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  List<DateTime> get availableMonths {
    final now = DateTime.now();

    return List.generate(24, (index) => DateTime(now.year, now.month - index));
  }

  List<FinanceTransaction> get monthlyTransactions {
    return widget.transactions.where((item) {
      final date = DateTime.tryParse(item.date);

      if (date == null) return false;

      return date.year == selectedMonth.year &&
          date.month == selectedMonth.month;
    }).toList();
  }

  double get monthlyIncome {
    return monthlyTransactions
        .where((item) => item.type == 'income')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get monthlyExpense {
    return monthlyTransactions
        .where((item) => item.type == 'expense')
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<String, double> get expenseByCategory {
    final Map<String, double> result = {};

    for (final item in monthlyTransactions) {
      if (item.type == 'expense') {
        result[item.category] = (result[item.category] ?? 0) + item.amount;
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final categories = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalExpense = monthlyExpense;
    final totalIncome = monthlyIncome;
    final difference = totalIncome - totalExpense;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // JUDUL DAN PILIH BULAN
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Analisis Keuangan',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B3A),
                ),
              ),
            ),
            DropdownButton<DateTime>(
              value: selectedMonth,
              underline: const SizedBox(),
              borderRadius: BorderRadius.circular(14),
              items: availableMonths.map((month) {
                return DropdownMenuItem(
                  value: month,
                  child: Text(
                    DateFormat('MMM yyyy', 'id_ID').format(month),
                    style: const TextStyle(fontSize: 13),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedMonth = value;
                  });
                }
              },
            ),
          ],
        ),

        const SizedBox(height: 15),

        // PEMASUKAN DAN PENGELUARAN
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                title: 'Pemasukan',
                amount: totalIncome,
                icon: Icons.south_west,
                color: const Color(0xFF087F6E),
                background: const Color(0xFFE8F5EF),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                title: 'Pengeluaran',
                amount: totalExpense,
                icon: Icons.north_east,
                color: const Color(0xFFE35D6A),
                background: const Color(0xFFFFEEEE),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // SISA UANG
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: const Color(0xFF172B3A),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'laba/rugi',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text(
                rupiah(difference),
                style: TextStyle(
                  color: difference >= 0
                      ? const Color(0xFF75D6AF)
                      : const Color(0xFFFF9292),
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                difference >= 0
                    ? 'Pengeluaran masih di bawah pemasukan.'
                    : 'Pengeluaran melebihi pemasukan.',
                style: const TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // DIAGRAM LINGKARAN
        const Text(
          'Pengeluaran Berdasarkan Kategori',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B3A),
          ),
        ),

        const SizedBox(height: 15),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
          ),
          child: categories.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(
                        Icons.pie_chart_outline,
                        size: 55,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Belum ada data pengeluaran',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    SizedBox(
                      height: 210,
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 48,
                          sectionsSpace: 4,
                          sections: List.generate(categories.length, (index) {
                            final item = categories[index];
                            final percentage = item.value / totalExpense * 100;

                            return PieChartSectionData(
                              color: chartColors[index % chartColors.length],
                              value: item.value,
                              title: '${percentage.toStringAsFixed(0)}%',
                              radius: 65,
                              titleStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    // LEGENDA KATEGORI
                    ...List.generate(categories.length, (index) {
                      final item = categories[index];
                      final percentage = item.value / totalExpense * 100;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 11,
                              height: 11,
                              decoration: BoxDecoration(
                                color: chartColors[index % chartColors.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.key,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF172B3A),
                                ),
                              ),
                            ),
                            Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              rupiah(item.value),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required double amount,
    required IconData icon,
    required Color color,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(color: color, fontSize: 12)),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              rupiah(amount),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
