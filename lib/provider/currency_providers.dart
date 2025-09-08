// providers/currency_provider.dart
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class Currency {
  final String code;
  final String name;
  final String flag;

  Currency({required this.code, required this.name, required this.flag});
}

class ConversionResult {
  final double amount;
  final double convertedAmount;
  final String fromCurrency;
  final String toCurrency;
  final double rate;
  final DateTime timestamp;

  ConversionResult({
    required this.amount,
    required this.convertedAmount,
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.timestamp,
  });
}

class FavoritePair {
  final String fromCurrency;
  final String toCurrency;

  FavoritePair({required this.fromCurrency, required this.toCurrency});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoritePair &&
          runtimeType == other.runtimeType &&
          fromCurrency == other.fromCurrency &&
          toCurrency == other.toCurrency;

  @override
  int get hashCode => fromCurrency.hashCode ^ toCurrency.hashCode;
}

class CurrencyProvider with ChangeNotifier {
 
  
  static String _apiKey = ''; // Will be loaded from config
  static const String _baseUrl = 'https://api.exchangerate-api.com/v4/latest/';
  static const String _frankfurterUrl = 'https://api.frankfurter.app/latest';
  static const String _openExchangeUrl = 'https://openexchangerates.org/api/latest.json';

  // ignore: prefer_final_fields
  List<Currency> _currencies = [
    Currency(code: 'USD', name: 'US Dollar', flag: '🇺🇸'),
    Currency(code: 'EUR', name: 'Euro', flag: '🇪🇺'),
    Currency(code: 'GBP', name: 'British Pound', flag: '🇬🇧'),
    Currency(code: 'JPY', name: 'Japanese Yen', flag: '🇯🇵'),
    Currency(code: 'CAD', name: 'Canadian Dollar', flag: '🇨🇦'),
    Currency(code: 'AUD', name: 'Australian Dollar', flag: '🇦🇺'),
    Currency(code: 'CHF', name: 'Swiss Franc', flag: '🇨🇭'),
    Currency(code: 'CNY', name: 'Chinese Yuan', flag: '🇨🇳'),
    Currency(code: 'INR', name: 'Indian Rupee', flag: '🇮🇳'),
    Currency(code: 'BRL', name: 'Brazilian Real', flag: '🇧🇷'),
    Currency(code: 'RUB', name: 'Russian Ruble', flag: '🇷🇺'),
    Currency(code: 'KRW', name: 'South Korean Won', flag: '🇰🇷'),
    Currency(code: 'MXN', name: 'Mexican Peso', flag: '🇲🇽'),
    Currency(code: 'SGD', name: 'Singapore Dollar', flag: '🇸🇬'),
    Currency(code: 'NZD', name: 'New Zealand Dollar', flag: '🇳🇿'),
  ];

  String _fromCurrency = 'USD';
  String _toCurrency = 'EUR';
  double _amount = 1.0;
  double _convertedAmount = 0.0;
  double _exchangeRate = 0.0;
  bool _isLoading = false;
  String _error = '';
  Map<String, double> _historicalRates = {};
  Set<FavoritePair> _favorites = {};
  bool _useFallbackApi = false;

  List<Currency> get currencies => _currencies;
  String get fromCurrency => _fromCurrency;
  String get toCurrency => _toCurrency;
  double get amount => _amount;
  double get convertedAmount => _convertedAmount;
  double get exchangeRate => _exchangeRate;
  bool get isLoading => _isLoading;
  String get error => _error;
  Map<String, double> get historicalRates => _historicalRates;
  Set<FavoritePair> get favorites => _favorites;

  // Initialize the provider with API key
  Future<void> initialize() async {
    try {
      // Load API key from config file (create a config.json file in assets)
      final configString = await rootBundle.loadString('assets/config.json');
      final config = json.decode(configString);
      _apiKey = config['exchangeRateApiKey'] ?? '';
      
      if (_apiKey.isEmpty) {
        _useFallbackApi = true;
        print('Using fallback API (Frankfurter)');
      } else {
        print('API key loaded successfully');
      }
    } catch (e) {
      _useFallbackApi = true;
      print('Failed to load API key, using fallback: $e');
    }
    
    // Fetch initial rates
    await convertCurrency();
    await fetchHistoricalRates();
  }

  void setFromCurrency(String currency) {
    _fromCurrency = currency;
    notifyListeners();
    if (_amount > 0) {
      convertCurrency();
    }
  }

  void setToCurrency(String currency) {
    _toCurrency = currency;
    notifyListeners();
    if (_amount > 0) {
      convertCurrency();
    }
  }

  void setAmount(double amount) {
    _amount = amount;
    notifyListeners();
    if (amount > 0) {
      convertCurrency();
    }
  }

  void swapCurrencies() {
    final temp = _fromCurrency;
    _fromCurrency = _toCurrency;
    _toCurrency = temp;
    notifyListeners();
    if (_amount > 0) {
      convertCurrency();
    }
  }

  Future<void> convertCurrency() async {
    if (_fromCurrency == _toCurrency) {
      _convertedAmount = _amount;
      _exchangeRate = 1.0;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      late final http.Response response;
      
      if (!_useFallbackApi && _apiKey.isNotEmpty) {
        // Use ExchangeRate-API with API key
        response = await http.get(Uri.parse('$_baseUrl$_fromCurrency'));
      } else {
        // Use Frankfurter API (no API key needed)
        response = await http.get(
          Uri.parse('$_frankfurterUrl?from=$_fromCurrency&to=$_toCurrency')
        );
      }
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (!_useFallbackApi && _apiKey.isNotEmpty) {
          // ExchangeRate-API response format
          final rates = data['rates'];
          if (rates.containsKey(_toCurrency)) {
            _exchangeRate = rates[_toCurrency].toDouble();
            _convertedAmount = _amount * _exchangeRate;
            _error = '';
          } else {
            _error = 'Exchange rate not available for $_toCurrency';
          }
        } else {
          // Frankfurter API response format
          final rates = data['rates'];
          if (rates.containsKey(_toCurrency)) {
            _exchangeRate = rates[_toCurrency].toDouble();
            _convertedAmount = _amount * _exchangeRate;
            _error = '';
          } else {
            _error = 'Exchange rate not available for $_toCurrency';
          }
        }
      } else {
        _error = 'Failed to fetch exchange rates: ${response.statusCode}';
        // Try fallback if main API fails
        if (!_useFallbackApi) {
          _useFallbackApi = true;
          await convertCurrency(); // Retry with fallback
          return;
        }
      }
    } catch (e) {
      _error = 'Error fetching exchange rates: $e';
      // Try fallback if main API fails
      if (!_useFallbackApi) {
        _useFallbackApi = true;
        await convertCurrency(); // Retry with fallback
        return;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHistoricalRates() async {
    _historicalRates = {
      'Mon': 0.85,
      'Tue': 0.86,
      'Wed': 0.84,
      'Thu': 0.87,
      'Fri': 0.88,
      'Sat': 0.89,
      'Sun': 0.88,
    };
    notifyListeners();
  }

  void toggleFavorite(String from, String to) {
    final pair = FavoritePair(fromCurrency: from, toCurrency: to);
    if (_favorites.contains(pair)) {
      _favorites.remove(pair);
    } else {
      _favorites.add(pair);
    }
    notifyListeners();
  }

  bool isFavorite(String from, String to) {
    return _favorites.contains(FavoritePair(fromCurrency: from, toCurrency: to));
  }
}