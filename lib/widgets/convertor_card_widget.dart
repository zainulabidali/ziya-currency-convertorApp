// widgets/converter_card.dart - Updated version
import 'package:currency_convertor_app/provider/currency_providers.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ConverterCard extends StatefulWidget {
  @override
  _ConverterCardState createState() => _ConverterCardState();
}

class _ConverterCardState extends State<ConverterCard> {
  final TextEditingController _amountController = TextEditingController();
  final FocusNode _amountFocusNode = FocusNode();
  bool _isConverting = false;

  @override
  void initState() {
    super.initState();
    _amountController.text = '1.0'; // Default amount
  }

  @override
  void dispose() {
    _amountController.dispose();
    _amountFocusNode.dispose();
    super.dispose();
  }

  Future<void> _performConversion(BuildContext context) async {
    final provider = Provider.of<CurrencyProvider>(context, listen: false);
    
    setState(() {
      _isConverting = true;
    });
    
    try {
      await provider.convertCurrency();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Conversion failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isConverting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Update controller text only if it's different to avoid cursor jumping
    if (_amountController.text != provider.amount.toString() && !_amountFocusNode.hasFocus) {
      _amountController.text = provider.amount.toString();
      _amountController.selection = TextSelection.collapsed(
        offset: _amountController.text.length
      );
    }

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      shadowColor: Theme.of(context).primaryColor.withOpacity(0.2),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.currency_exchange, 
                     color: const Color.fromARGB(255, 44, 45, 65), size: 24),
                SizedBox(width: 10),
                Text(
                  'Currency Converter',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: const Color.fromARGB(255, 44, 45, 65),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            
            _buildCurrencyRow(
              context,
              title: 'From',
              value: provider.fromCurrency,
              onChanged: (newValue) {
                provider.setFromCurrency(newValue);
                _performConversion(context);
              },
            ),
            
            Container(
              margin: EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Icons.swap_vert, 
                          color: Theme.of(context).primaryColor,
                          size: 28),
                onPressed: () {
                  provider.swapCurrencies();
                  _performConversion(context);
                },
              ),
            ),
            
            // To Currency
            _buildCurrencyRow(
              context,
              title: 'To',
              value: provider.toCurrency,
              onChanged: (newValue) {
                provider.setToCurrency(newValue);
                _performConversion(context);
              },
            ),
            
            SizedBox(height: 30),
            
            TextField(
              controller: _amountController,
              focusNode: _amountFocusNode,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Amount to Convert',
                labelStyle: TextStyle(color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[400]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Theme.of(context).primaryColor,
                    width: 2,
                  ),
                ),
                prefixIcon: Icon(Icons.attach_money, 
                                color: Theme.of(context).primaryColor),
                filled: true,
                fillColor: Colors.grey[50],
                suffixIcon: _isConverting 
                  ? Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor
                        ),
                      ),
                    )
                  : null,
              ),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              onChanged: (value) {
                final amount = double.tryParse(value) ?? 0.0;
                provider.setAmount(amount);
              },
              onSubmitted: (value) {
                _performConversion(context);
              },
            ),
            
            SizedBox(height: 25),
            
            // Convert Button
            if (!_isConverting && provider.amount > 0)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _performConversion(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:const Color.fromARGB(255, 44, 45, 65),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    'Convert Currency',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            
            if (_isConverting || provider.amount > 0) SizedBox(height: 20),
            
            _buildResult(context),
            
            SizedBox(height: 20),
            
            _buildFavoriteButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencyRow(
    BuildContext context, {
    required String title,
    required String value,
    required Function(String) onChanged,
  }) {
    final provider = Provider.of<CurrencyProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                fontSize: 16,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: Icon(Icons.arrow_drop_down, 
                          color:const Color.fromARGB(255, 44, 45, 65),),
                items: provider.currencies.map((currency) {
                  return DropdownMenuItem<String>(
                    value: currency.code,
                    child: Container(
                      constraints: BoxConstraints(maxWidth: screenWidth * 0.5),
                      child: Row(
                        children: [
                          Text(currency.flag, style: TextStyle(fontSize: 20)),
                          SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              '${currency.code} - ${_getShortName(currency.name)}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue != null) {
                    onChanged(newValue);
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getShortName(String fullName) {
    if (fullName.length > 15) {
      return fullName.split(' ')[0]; 
    }
    return fullName;
  }

  Widget _buildResult(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);
    
    if (provider.isLoading || _isConverting) {
      return Container(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
             const Color.fromARGB(255, 44, 45, 65),
              ),
            ),
            SizedBox(height: 10),
            Text(
              'Fetching latest rates...',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }
    
    if (provider.error.isNotEmpty) {
      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                provider.error,
                style: TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),
          ],
        ),
      );
    }
    
    if (provider.amount <= 0) {
      return Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          'Enter an amount to convert',
          style: TextStyle(color: Colors.blue[700], fontSize: 14),
          textAlign: TextAlign.center,
        ),
      );
    }
    
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).primaryColor.withOpacity(0.2)
        ),
      ),
      child: Column(
        children: [
          Text(
            '${provider.amount.toStringAsFixed(2)} ${provider.fromCurrency} =',
            style: TextStyle(fontSize: 16, color: Colors.grey[700]),
          ),
          SizedBox(height: 8),
          Text(
            '${provider.convertedAmount.toStringAsFixed(2)} ${provider.toCurrency}',
            style: TextStyle(
              fontSize: 28, 
              fontWeight: FontWeight.bold, 
              color: const Color.fromARGB(255, 44, 45, 65),
            ),
          ),
          SizedBox(height: 12),
          Divider(height: 1, color: Colors.grey[300]),
          SizedBox(height: 12),
          Text(
            '1 ${provider.fromCurrency} = ${provider.exchangeRate.toStringAsFixed(6)} ${provider.toCurrency}',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteButton(BuildContext context) {
    final provider = Provider.of<CurrencyProvider>(context);
    final isFavorite = provider.isFavorite(provider.fromCurrency, provider.toCurrency);
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border, 
          size: 24,
        ),
        label: Text(
          isFavorite ? 'Remove from Favorites' : 'Add to Favorites',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        onPressed: () {
          provider.toggleFavorite(provider.fromCurrency, provider.toCurrency);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isFavorite 
                  ? 'Removed from favorites' 
                  : 'Added to favorites',
                style: TextStyle(fontSize: 16),
              ),
              backgroundColor: isFavorite 
                ? Colors.grey[600] 
                : Theme.of(context).primaryColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isFavorite 
            ? Color.fromARGB(255, 238, 104, 94) 
            : Color.fromARGB(255, 89, 152, 79),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)
          ),
          elevation: 2,
        ),
      ),
    );
  }
}