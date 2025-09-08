// screens/home_screen.dart
import 'package:currency_convertor_app/provider/currency_providers.dart';
import 'package:currency_convertor_app/widgets/convertor_card_widget.dart';
import 'package:currency_convertor_app/widgets/favret_list.dart';
import 'package:currency_convertor_app/widgets/history_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CurrencyProvider>(context, listen: false).convertCurrency();
      Provider.of<CurrencyProvider>(
        context,
        listen: false,
      ).fetchHistoricalRates();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Currency Converter',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color.fromARGB(255, 44, 45, 65),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color.fromARGB(255, 181, 183, 230),
          indicatorWeight: 6,
          tabs: [
            Tab(
              child: Text(
                'Converter',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            Tab(
              child: Text(
                'Favorites',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [ConverterCard(), SizedBox(height: 20), HistoryChart()],
            ),
          ),

          // Favorites Tab
          FavoritesList(),
        ],
      ),
    );
  }
}
