// widgets/favorites_list.dart
import 'package:currency_convertor_app/provider/currency_providers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FavoritesList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);
    
    if (provider.favorites.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No favorite currency pairs',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Add pairs from the converter tab',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      itemCount: provider.favorites.length,
      itemBuilder: (context, index) {
        final pair = provider.favorites.elementAt(index);
        final fromCurrency = provider.currencies.firstWhere((c) => c.code == pair.fromCurrency);
        final toCurrency = provider.currencies.firstWhere((c) => c.code == pair.toCurrency);
        
        return Dismissible(
          key: Key('${pair.fromCurrency}-${pair.toCurrency}'),
          background: Container(color: Colors.red),
          onDismissed: (direction) {
            provider.toggleFavorite(pair.fromCurrency, pair.toCurrency);
          },
          child: ListTile(
            leading: CircleAvatar(
              child: Text(fromCurrency.flag),
            ),
            title: Text('${fromCurrency.code} → ${toCurrency.code}'),
            subtitle: Text('${fromCurrency.name} to ${toCurrency.name}'),
            trailing: IconButton(
              icon: Icon(Icons.clear, color: Colors.red),
              onPressed: () {
                provider.toggleFavorite(pair.fromCurrency, pair.toCurrency);
              },
            ),
            onTap: () {
              provider.setFromCurrency(pair.fromCurrency);
              provider.setToCurrency(pair.toCurrency);
              Provider.of<CurrencyProvider>(context, listen: false).convertCurrency();
              
        
              DefaultTabController.of(context)?.animateTo(0);
            },
          ),
        );
      },
    );
  }
}