import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:currency_convertor_app/provider/currency_providers.dart';

class HistoryChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);
    final entries = provider.historicalRates.entries.toList();

    if (entries.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Exchange Rate History (7 days)',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              Text(
                '${provider.fromCurrency} to ${provider.toCurrency}',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              SizedBox(height: 20),
              Container(
                height: 200,
                alignment: Alignment.center,
                child: Text(
                  'Historical data not available\nPull down to refresh',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final data = entries
        .map((entry) => _RateData(entry.key, entry.value))
        .toList();

    final rates = data.map((d) => d.rate).toList();
    final minRate = rates.reduce((a, b) => a < b ? a : b);
    final maxRate = rates.reduce((a, b) => a > b ? a : b);
    final range = maxRate - minRate;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Exchange Rate History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(
                  label: Text(
                    'Current: ${provider.exchangeRate.toStringAsFixed(4)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  backgroundColor: const Color.fromARGB(255, 44, 45, 65),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '${provider.fromCurrency} to ${provider.toCurrency} (7 days)',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            SizedBox(height: 20),

            SizedBox(
              height: 200,
              child: SfCartesianChart(
                margin: EdgeInsets.zero,
                plotAreaBorderWidth: 0,
                tooltipBehavior: TooltipBehavior(
                  enable: true,
                  header: '',
                  format: 'point.x : point.y',
                ),
                primaryXAxis: CategoryAxis(
                  labelRotation: -45,
                  majorGridLines: MajorGridLines(width: 0),
                  axisLine: AxisLine(width: 0),
                ),
                primaryYAxis: NumericAxis(
                  minimum: minRate - (range * 0.1),
                  maximum: maxRate + (range * 0.1),
                  numberFormat: null,
                  majorGridLines: MajorGridLines(
                    color: Colors.grey[300],
                    width: 1,
                  ),
                  axisLine: AxisLine(width: 0),
                  majorTickLines: MajorTickLines(size: 0),
                ),
                series: <CartesianSeries<_RateData, String>>[
                  LineSeries<_RateData, String>(
                    dataSource: data,
                    xValueMapper: (_RateData datum, _) => datum.date,
                    yValueMapper: (_RateData datum, _) => datum.rate,
                    color: Theme.of(context).primaryColor,
                    width: 3,
                    markerSettings: MarkerSettings(
                      isVisible: true,
                      shape: DataMarkerType.circle,
                      borderWidth: 2,
                      borderColor: const Color.fromARGB(255, 44, 45, 65),
                      color: Colors.white,
                    ),
                    dataLabelSettings: DataLabelSettings(
                      isVisible: true,
                      labelAlignment: ChartDataLabelAlignment.top,
                      textStyle: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Summary statistics
            SizedBox(height: 16),
            _buildStatsSummary(data, context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSummary(List<_RateData> data, BuildContext context) {
    if (data.isEmpty) return SizedBox();

    final rates = data.map((d) => d.rate).toList();
    final minRate = rates.reduce((a, b) => a < b ? a : b);
    final maxRate = rates.reduce((a, b) => a > b ? a : b);
    final avgRate = rates.reduce((a, b) => a + b) / rates.length;

    // Calculate trend (up/down)
    final firstRate = data.first.rate;
    final lastRate = data.last.rate;
    final isUpwardTrend = lastRate > firstRate;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _StatItem(
          label: 'Min',
          value: minRate.toStringAsFixed(4),
          color: Colors.red,
        ),
        _StatItem(
          label: 'Avg',
          value: avgRate.toStringAsFixed(4),
          color: Colors.grey,
        ),
        _StatItem(
          label: 'Max',
          value: maxRate.toStringAsFixed(4),
          color: Colors.green,
        ),
        Column(
          children: [
            Text(
              'Trend',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Icon(
              isUpwardTrend ? Icons.trending_up : Icons.trending_down,
              color: isUpwardTrend ? Colors.green : Colors.red,
              size: 20,
            ),
          ],
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _RateData {
  final String date;
  final double rate;

  _RateData(this.date, this.rate);
}
