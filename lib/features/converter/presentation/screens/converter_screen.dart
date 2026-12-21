import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../../core/utils/math_parser.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';

/// Multi-category scientific unit converter & offline-cached live currency converter (156 currencies).
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final StorageService _storage = getIt<StorageService>();

  // Unit Converter State
  final TextEditingController _unitInput = TextEditingController(text: "1");
  String _unitCategory = "Length";
  String _unitFrom = "m";
  String _unitTo = "km";
  String _unitResult = "";
  String _unitNumericResult = "";

  // Currency Converter State
  final TextEditingController _currencyInput = TextEditingController(text: "100");
  String _currencyFrom = "USD";
  String _currencyTo = "INR";
  String _currencyResult = "";
  String _currencyRateLine = "";
  String _currencyNumericResult = "";

  Map<String, double> _liveRates = {};
  DateTime? _lastUpdated;
  bool _isLoadingRates = false;
  String _ratesStatus = "Offline Backup Rates";

  static const Map<String, Map<String, double>> _unitFactors = {
    'Length': {
      'mm': 0.001,
      'cm': 0.01,
      'm': 1.0,
      'km': 1000.0,
      'in': 0.0254,
      'ft': 0.3048,
      'yd': 0.9144,
      'mile': 1609.344,
    },
    'Mass': {
      'mg': 0.000001,
      'g': 0.001,
      'kg': 1.0,
      't': 1000.0,
      'oz': 0.028349523125,
      'lb': 0.45359237,
    },
    'Data': {
      'B': 1.0,
      'KB': 1024.0,
      'MB': 1048576.0,
      'GB': 1073741824.0,
      'TB': 1099511627776.0,
    },
    'Time': {
      's': 1.0,
      'min': 60.0,
      'hr': 3600.0,
      'day': 86400.0,
      'wk': 604800.0,
    },
  };

  static const List<String> _tempUnits = ['°C', '°F', 'K'];
  static const List<String> _categories = ['Length', 'Mass', 'Temp', 'Data', 'Time'];

  static const Map<String, String> _currencyNames = {
    'AED': 'United Arab Emirates Dirham',
    'AFN': 'Afghanistan Afghani',
    'ALL': 'Albania Lek',
    'AMD': 'Armenia Dram',
    'ANG': 'Netherlands Antilles Guilder',
    'AOA': 'Angola Kwanza',
    'ARS': 'Argentina Peso',
    'AUD': 'Australia Dollar',
    'AWG': 'Aruba Guilder',
    'AZN': 'Azerbaijan Manat',
    'BAM': 'Bosnia & Herzegovina Convertible Mark',
    'BBD': 'Barbados Dollar',
    'BDT': 'Bangladesh Taka',
    'BGN': 'Bulgaria Lev',
    'BHD': 'Bahrain Dinar',
    'BIF': 'Burundi Franc',
    'BMD': 'Bermuda Dollar',
    'BND': 'Brunei Darussalam Dollar',
    'BOB': 'Bolivia Boliviano',
    'BRL': 'Brazil Real',
    'BSD': 'Bahamas Dollar',
    'BTN': 'Bhutan Ngultrum',
    'BWP': 'Botswana Pula',
    'BYN': 'Belarus Ruble',
    'BZD': 'Belize Dollar',
    'CAD': 'Canada Dollar',
    'CDF': 'Congo Democratic Republic Franc',
    'CHF': 'Switzerland Franc',
    'CLP': 'Chile Peso',
    'CNY': 'China Yuan Renminbi',
    'COP': 'Colombia Peso',
    'CRC': 'Costa Rica Colon',
    'CUP': 'Cuba Peso',
    'CVE': 'Cape Verde Escudo',
    'CZK': 'Czech Republic Koruna',
    'DJF': 'Djibouti Franc',
    'DKK': 'Denmark Krone',
    'DOP': 'Dominican Republic Peso',
    'DZD': 'Algeria Dinar',
    'EGP': 'Egypt Pound',
    'ERN': 'Eritrea Nakfa',
    'ETB': 'Ethiopia Birr',
    'EUR': 'Eurozone Euro',
    'FJD': 'Fiji Dollar',
    'FKP': 'Falkland Islands Pound',
    'GBP': 'United Kingdom Pound Sterling',
    'GEL': 'Georgia Lari',
    'GHS': 'Ghana Cedi',
    'GIP': 'Gibraltar Pound',
    'GMD': 'Gambia Dalasi',
    'GNF': 'Guinea Franc',
    'GTQ': 'Guatemala Quetzal',
    'GYD': 'Guyana Dollar',
    'HKD': 'Hong Kong Dollar',
    'HNL': 'Honduras Lempira',
    'HRK': 'Croatia Kuna',
    'HTG': 'Haiti Gourde',
    'HUF': 'Hungary Forint',
    'IDR': 'Indonesia Rupiah',
    'ILS': 'Israel Shekel',
    'INR': 'India Rupee',
    'IQD': 'Iraq Dinar',
    'IRR': 'Iran Rial',
    'ISK': 'Iceland Krona',
    'JMD': 'Jamaica Dollar',
    'JOD': 'Jordan Dinar',
    'JPY': 'Japan Yen',
    'KES': 'Kenya Shilling',
    'KGS': 'Kyrgyzstan Som',
    'KHR': 'Cambodia Riel',
    'KMF': 'Comoros Franc',
    'KPW': 'Korea North Won',
    'KRW': 'Korea South Won',
    'KWD': 'Kuwait Dinar',
    'KYD': 'Cayman Islands Dollar',
    'KZT': 'Kazakhstan Tenge',
    'LAK': 'Laos Kip',
    'LBP': 'Lebanon Pound',
    'LKR': 'Sri Lanka Rupee',
    'LRD': 'Liberia Dollar',
    'LSL': 'Lesotho Loti',
    'LYD': 'Libya Dinar',
    'MAD': 'Morocco Dirham',
    'MDL': 'Moldova Leu',
    'MGA': 'Madagascar Ariary',
    'MKD': 'Macedonia Denar',
    'MMK': 'Myanmar Kyat',
    'MNT': 'Mongolia Tughrik',
    'MOP': 'Macau Pataca',
    'MRU': 'Mauritania Ouguiya',
    'MUR': 'Mauritius Rupee',
    'MVR': 'Maldives Rufiyaa',
    'MWK': 'Malawi Kwacha',
    'MXN': 'Mexico Peso',
    'MYR': 'Malaysia Ringgit',
    'MZN': 'Mozambique Metical',
    'NAD': 'Namibia Dollar',
    'NGN': 'Nigeria Naira',
    'NIO': 'Nicaragua Cordoba',
    'NOK': 'Norway Krone',
    'NPR': 'Nepal Rupee',
    'NZD': 'New Zealand Dollar',
    'OMR': 'Oman Rial',
    'PAB': 'Panama Balboa',
    'PEN': 'Peru Sol',
    'PGK': 'Papua New Guinea Kina',
    'PHP': 'Philippines Peso',
    'PKR': 'Pakistan Rupee',
    'PLN': 'Poland Zloty',
    'PYG': 'Paraguay Guarani',
    'QAR': 'Qatar Riyal',
    'RON': 'Romania Leu',
    'RSD': 'Serbia Dinar',
    'RUB': 'Russia Ruble',
    'RWF': 'Rwanda Franc',
    'SAR': 'Saudi Arabia Riyal',
    'SBD': 'Solomon Islands Dollar',
    'SCR': 'Seychelles Rupee',
    'SDG': 'Sudan Pound',
    'SEK': 'Sweden Krona',
    'SGD': 'Singapore Dollar',
    'SHP': 'St. Helena Pound',
    'SLL': 'Sierra Leone Leone',
    'SOS': 'Somalia Shilling',
    'SRD': 'Suriname Dollar',
    'SSP': 'South Sudan Pound',
    'STN': 'Sao Tome & Principe Dobra',
    'SVC': 'El Salvador Colon',
    'SYP': 'Syria Pound',
    'SZL': 'Eswatini Lilangeni',
    'THB': 'Thailand Baht',
    'TJS': 'Tajikistan Somoni',
    'TMT': 'Turkmenistan Manat',
    'TND': 'Tunisia Dinar',
    'TOP': "Tonga Pa'anga",
    'TRY': 'Turkey Lira',
    'TTD': 'Trinidad & Tobago Dollar',
    'TWD': 'Taiwan New Dollar',
    'TZS': 'Tanzania Shilling',
    'UAH': 'Ukraine Hryvnia',
    'UGX': 'Uganda Shilling',
    'USD': 'United States Dollar',
    'UYU': 'Uruguay Peso',
    'UZS': 'Uzbekistan Som',
    'VES': 'Venezuela Bolivar',
    'VND': 'Vietnam Dong',
    'VUV': 'Vanuatu Vatu',
    'WST': 'Samoa Tala',
    'XAF': 'Central African CFA Franc BEAC',
    'XCD': 'East Caribbean Dollar',
    'XOF': 'West African CFA Franc BCEAO',
    'XPF': 'CFP Franc',
    'YER': 'Yemen Rial',
    'ZAR': 'South Africa Rand',
    'ZMW': 'Zambia Kwacha',
    'ZWL': 'Zimbabwe Dollar',
  };

  static const Map<String, double> _fallbackUsdRates = {
    'AED': 3.67, 'AFN': 70.80, 'ALL': 92.50, 'AMD': 388.00, 'ANG': 1.79,
    'AOA': 850.00, 'ARS': 890.00, 'AUD': 1.50, 'AWG': 1.79, 'AZN': 1.70,
    'BAM': 1.80, 'BBD': 2.00, 'BDT': 117.00, 'BGN': 1.80, 'BHD': 0.38,
    'BIF': 2870.00, 'BMD': 1.00, 'BND': 1.35, 'BOB': 6.91, 'BRL': 5.15,
    'BSD': 1.00, 'BTN': 83.50, 'BWP': 13.60, 'BYN': 3.27, 'BZD': 2.00,
    'CAD': 1.36, 'CDF': 2780.00, 'CHF': 0.91, 'CLP': 920.00, 'CNY': 7.24,
    'COP': 3820.00, 'CRC': 515.00, 'CUP': 24.00, 'CVE': 101.40, 'CZK': 22.80,
    'DJF': 177.70, 'DKK': 6.86, 'DOP': 58.20, 'DZD': 134.50, 'EGP': 47.10,
    'ERN': 15.00, 'ETB': 57.30, 'EUR': 0.92, 'FJD': 2.24, 'FKP': 0.79,
    'GBP': 0.79, 'GEL': 2.72, 'GHS': 14.50, 'GIP': 0.79, 'GMD': 67.80,
    'GNF': 8600.00, 'GTQ': 7.76, 'GYD': 209.00, 'HKD': 7.81, 'HNL': 24.70,
    'HRK': 7.00, 'HTG': 132.00, 'HUF': 355.00, 'IDR': 15980.00, 'ILS': 3.72,
    'INR': 83.50, 'IQD': 1310.00, 'IRR': 42000.00, 'ISK': 138.00, 'JMD': 155.00,
    'JOD': 0.71, 'JPY': 156.45, 'KES': 131.00, 'KGS': 88.50, 'KHR': 4080.00,
    'KMF': 452.00, 'KPW': 900.00, 'KRW': 1362.40, 'KWD': 0.31, 'KYD': 0.83,
    'KZT': 442.00, 'LAK': 21400.00, 'LBP': 89500.00, 'LKR': 299.50, 'LRD': 194.00,
    'LSL': 18.25, 'LYD': 4.83, 'MAD': 10.02, 'MDL': 17.70, 'MGA': 4400.00,
    'MKD': 56.50, 'MMK': 2100.00, 'MNT': 3450.00, 'MOP': 8.05, 'MRU': 39.60,
    'MUR': 46.20, 'MVR': 15.40, 'MWK': 1730.00, 'MXN': 16.68, 'MYR': 4.69,
    'MZN': 63.90, 'NAD': 18.25, 'NGN': 1450.00, 'NIO': 36.80, 'NOK': 10.70,
    'NPR': 133.60, 'NZD': 1.63, 'OMR': 0.38, 'PAB': 1.00, 'PEN': 3.72,
    'PGK': 3.87, 'PHP': 57.85, 'PKR': 278.20, 'PLN': 3.93, 'PYG': 7450.00,
    'QAR': 3.64, 'RON': 4.58, 'RSD': 108.00, 'RUB': 90.85, 'RWF': 1300.00,
    'SAR': 3.75, 'SBD': 8.50, 'SCR': 13.50, 'SDG': 601.00, 'SEK': 10.74,
    'SGD': 1.35, 'SHP': 0.79, 'SLL': 22000.00, 'SOS': 571.00, 'SRD': 34.20,
    'SSP': 1000.00, 'STN': 22.50, 'SVC': 8.75, 'SYP': 13000.00, 'SZL': 18.25,
    'THB': 36.35, 'TJS': 10.90, 'TMT': 3.50, 'TND': 3.12, 'TOP': 2.35,
    'TRY': 32.22, 'TTD': 6.76, 'TWD': 32.30, 'TZS': 2590.00, 'UAH': 39.80,
    'UGX': 3780.00, 'USD': 1.0, 'UYU': 38.50, 'UZS': 12600.00, 'VES': 36.50,
    'VND': 25425.00, 'VUV': 118.00, 'WST': 2.70, 'XAF': 603.00, 'XCD': 2.70,
    'XOF': 603.00, 'XPF': 110.00, 'YER': 250.00, 'ZAR': 18.25, 'ZMW': 25.20,
    'ZWL': 361.90,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadCachedRates();
    _convertUnits();
    _convertCurrency();
    _fetchLiveRates();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _unitInput.dispose();
    _currencyInput.dispose();
    super.dispose();
  }

  void _loadCachedRates() {
    final cached = _storage.getCachedCurrencyRates();
    if (cached.isNotEmpty) {
      _liveRates = cached;
      _lastUpdated = _storage.getCachedCurrencyRatesTime();
      final timeLabel = _lastUpdated != null
          ? DateFormat('MMM d, HH:mm').format(_lastUpdated!)
          : '';
      _ratesStatus = timeLabel.isEmpty ? "Cached rates" : "Cached ($timeLabel)";
    }
  }

  Future<void> _fetchLiveRates() async {
    if (_isLoadingRates) return;
    setState(() {
      _isLoadingRates = true;
      _ratesStatus = "Syncing live rates...";
    });
    try {
      final response = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 8));
      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['result'] == 'success' && data['rates'] != null) {
          final Map<String, dynamic> rawRates = data['rates'];
          final Map<String, double> parsedRates = {};
          rawRates.forEach((key, value) {
            if (value is num) parsedRates[key] = value.toDouble();
          });
          await _storage.saveCachedCurrencyRates(parsedRates);
          if (!mounted) return;
          setState(() {
            _liveRates = parsedRates;
            _lastUpdated = DateTime.now();
            _isLoadingRates = false;
            _ratesStatus = "Live • ${DateFormat('HH:mm').format(_lastUpdated!)}";
          });
          _convertCurrency();
          return;
        }
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _isLoadingRates = false;
      if (_liveRates.isNotEmpty && _lastUpdated != null) {
        _ratesStatus = "Offline cache (${DateFormat('MMM d, HH:mm').format(_lastUpdated!)})";
      } else {
        _ratesStatus = "Offline backup (Tap to retry)";
      }
    });
  }

  List<String> _unitsForCategory(String category) {
    if (category == 'Temp') return _tempUnits;
    return _unitFactors[category]!.keys.toList();
  }

  void _selectCategory(String cat) {
    HapticHelper.triggerLightImpact();
    final units = _unitsForCategory(cat);
    setState(() {
      _unitCategory = cat;
      _unitFrom = units[0];
      _unitTo = units.length > 1 ? units[1] : units[0];
    });
    _convertUnits();
  }

  void _convertUnits() {
    final double? val = double.tryParse(_unitInput.text.trim());
    if (val == null || !val.isFinite) {
      setState(() {
        _unitResult = "Enter a valid number";
        _unitNumericResult = "";
      });
      return;
    }

    double finalVal;
    if (_unitCategory == 'Temp') {
      finalVal = _convertTemperature(val, _unitFrom, _unitTo);
    } else {
      final factors = _unitFactors[_unitCategory]!;
      final baseVal = val * (factors[_unitFrom] ?? 1.0);
      finalVal = baseVal / (factors[_unitTo] ?? 1.0);
    }

    final formatted = MathParser.formatNumber(finalVal, maxDecimals: 6);
    setState(() {
      _unitNumericResult = formatted;
      _unitResult = "${MathParser.formatNumber(val, maxDecimals: 4)} $_unitFrom  =  $formatted $_unitTo";
    });
  }

  double _convertTemperature(double val, String from, String to) {
    double celsius;
    switch (from) {
      case '°F':
        celsius = (val - 32) * 5 / 9;
        break;
      case 'K':
        celsius = val - 273.15;
        break;
      default:
        celsius = val;
    }
    switch (to) {
      case '°F':
        return (celsius * 9 / 5) + 32;
      case 'K':
        return celsius + 273.15;
      default:
        return celsius;
    }
  }

  void _convertCurrency() {
    final double? val = double.tryParse(_currencyInput.text.trim());
    if (val == null || !val.isFinite) {
      setState(() {
        _currencyResult = "Enter a valid amount";
        _currencyRateLine = "";
        _currencyNumericResult = "";
      });
      return;
    }

    final activeRates = _liveRates.isNotEmpty ? _liveRates : _fallbackUsdRates;
    final fromRate = activeRates[_currencyFrom] ?? 1.0;
    final toRate = activeRates[_currencyTo] ?? 1.0;

    // Always compute unit exchange rate directly (avoids NaN when amount is 0)
    final double unitRate = toRate / fromRate;
    final double converted = val * unitRate;

    setState(() {
      _currencyNumericResult = converted.toStringAsFixed(2);
      _currencyResult = "${MathParser.formatNumber(val, maxDecimals: 2)} $_currencyFrom  =  ${converted.toStringAsFixed(2)} $_currencyTo";
      _currencyRateLine = "1 $_currencyFrom = ${MathParser.formatNumber(unitRate, maxDecimals: 4)} $_currencyTo";
    });
  }

  void _copyValue(String value, String themeName) {
    if (value.isEmpty) return;
    HapticHelper.triggerLightImpact();
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
          duration: const Duration(milliseconds: 1300),
          content: Text(
            "Copied $value",
            style: AppTextStyles.bodyStyle(themeName, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);

    return CustomScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: accent),
          onPressed: () {
            HapticHelper.triggerLightImpact();
            Navigator.pop(context);
          },
        ),
        title: Text(
          "CONVERTER SUITE",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accent,
          indicatorWeight: 2.5,
          labelColor: accent,
          unselectedLabelColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
          dividerColor: AppTheme.getDividerColor(themeName),
          labelStyle: AppTextStyles.bodyStyle(themeName, fontSize: 13, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: "Units"),
            Tab(text: "Currency (156)"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUnitTab(themeName, accent),
          _buildCurrencyTab(themeName, accent),
        ],
      ),
    );
  }

  Widget _buildUnitTab(String themeName, Color accent) {
    final units = _unitsForCategory(_unitCategory);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Category Filter Chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, idx) {
                final cat = _categories[idx];
                final active = _unitCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  onSelected: (_) => _selectCategory(cat),
                  selectedColor: accent,
                  backgroundColor: AppTheme.getSurfaceColor(themeName, alpha: 0.72),
                  side: BorderSide(
                    color: active ? accent : AppTheme.getBorderSide(themeName).color,
                  ),
                  labelStyle: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    customColor: active
                        ? AppTheme.getOnAccentColor(accent)
                        : AppTheme.getSubtleTextColor(themeName, alpha: 0.8),
                  ),
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          _buildInputField(
            "Value to convert",
            _unitInput,
            themeName,
            accent,
            signed: true,
            onChanged: (_) => _convertUnits(),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  "From",
                  _unitFrom,
                  units,
                  themeName,
                  accent,
                  (val) {
                    if (val == null) return;
                    setState(() => _unitFrom = val);
                    _convertUnits();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  HapticHelper.triggerLightImpact();
                  setState(() {
                    final tmp = _unitFrom;
                    _unitFrom = _unitTo;
                    _unitTo = tmp;
                  });
                  _convertUnits();
                },
                tooltip: "Swap units",
                icon: Icon(Icons.swap_horiz_rounded, color: accent),
                style: IconButton.styleFrom(
                  backgroundColor: accent.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildDropdown(
                  "To",
                  _unitTo,
                  units,
                  themeName,
                  accent,
                  (val) {
                    if (val == null) return;
                    setState(() => _unitTo = val);
                    _convertUnits();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _buildResultCard(
            themeName: themeName,
            accent: accent,
            title: "${_unitCategory.toUpperCase()} RESULT",
            primaryText: _unitResult,
            onCopy: _unitNumericResult.isEmpty
                ? null
                : () => _copyValue(_unitNumericResult, themeName),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyTab(String themeName, Color accent) {
    final codes = _currencyNames.keys.toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInputField(
            "Amount",
            _currencyInput,
            themeName,
            accent,
            signed: false,
            onChanged: (_) => _convertCurrency(),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _buildCurrencySelectorButton(
                  "From",
                  _currencyFrom,
                  codes,
                  themeName,
                  accent,
                  (val) {
                    setState(() => _currencyFrom = val);
                    _convertCurrency();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  HapticHelper.triggerLightImpact();
                  setState(() {
                    final tmp = _currencyFrom;
                    _currencyFrom = _currencyTo;
                    _currencyTo = tmp;
                  });
                  _convertCurrency();
                },
                tooltip: "Swap currencies",
                icon: Icon(Icons.compare_arrows_rounded, color: accent),
                style: IconButton.styleFrom(
                  backgroundColor: accent.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCurrencySelectorButton(
                  "To",
                  _currencyTo,
                  codes,
                  themeName,
                  accent,
                  (val) {
                    setState(() => _currencyTo = val);
                    _convertCurrency();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _buildResultCard(
            themeName: themeName,
            accent: accent,
            title: "CONVERTED AMOUNT",
            primaryText: _currencyResult,
            subtitleText: _currencyRateLine,
            onCopy: _currencyNumericResult.isEmpty
                ? null
                : () => _copyValue(_currencyNumericResult, themeName),
          ),
          const SizedBox(height: 16),

          // Live Status Pill
          Center(
            child: InkWell(
              onTap: _isLoadingRates ? null : _fetchLiveRates,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: AppTheme.getSurfaceColor(themeName, alpha: 0.72),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_isLoadingRates)
                      SizedBox(
                        width: 11,
                        height: 11,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.6,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      )
                    else
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _liveRates.isNotEmpty
                              ? AppTheme.getSuccessColor(themeName)
                              : AppTheme.getWarningColor(themeName),
                          shape: BoxShape.circle,
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      _ratesStatus,
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 11.5,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.75),
                      ),
                    ),
                    if (!_isLoadingRates) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.refresh_rounded, size: 14, color: accent),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard({
    required String themeName,
    required Color accent,
    required String title,
    required String primaryText,
    String? subtitleText,
    VoidCallback? onCopy,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(themeName, alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.fromBorderSide(AppTheme.getBorderSide(themeName, active: true)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: AppTextStyles.labelStyle(themeName, fontSize: 10, customColor: accent),
              ),
              if (onCopy != null) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: onCopy,
                  borderRadius: BorderRadius.circular(8),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: AppTheme.getSubtleTextColor(themeName, alpha: 0.6),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            primaryText,
            style: AppTextStyles.displayStyle(
              themeName,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              glow: true,
            ),
            textAlign: TextAlign.center,
          ),
          if (subtitleText != null && subtitleText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subtitleText,
              style: AppTextStyles.monoStyle(
                themeName,
                fontSize: 12,
                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.65),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController ctrl,
    String themeName,
    Color accent, {
    required bool signed,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
        borderRadius: BorderRadius.circular(16),
        border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
      ),
      child: TextField(
        controller: ctrl,
        onChanged: onChanged,
        keyboardType: TextInputType.numberWithOptions(decimal: true, signed: signed),
        style: AppTextStyles.displayStyle(themeName, fontSize: 19, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: AppTextStyles.bodyStyle(
            themeName,
            fontSize: 12,
            customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.58),
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    String themeName,
    Color accent,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
        borderRadius: BorderRadius.circular(16),
        border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyStyle(
              themeName,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
            ),
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: items.contains(value) ? value : items.first,
              isExpanded: true,
              isDense: true,
              icon: Icon(Icons.keyboard_arrow_down_rounded, color: accent, size: 20),
              dropdownColor: AppTheme.getElevatedSurfaceColor(themeName),
              style: AppTextStyles.monoStyle(
                themeName,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                customColor: accent,
              ),
              items: items
                  .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
                  .toList(),
              onChanged: (val) {
                HapticHelper.triggerLightImpact();
                onChanged(val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencySelectorButton(
    String label,
    String currentValue,
    List<String> list,
    String themeName,
    Color accent,
    ValueChanged<String> onSelected,
  ) {
    final displayName = _currencyNames[currentValue] ?? '';

    return InkWell(
      onTap: () => _showCurrencySearchSheet(currentValue, list, themeName, accent, onSelected),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
          borderRadius: BorderRadius.circular(16),
          border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.bodyStyle(
                      themeName,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    currentValue,
                    style: AppTextStyles.monoStyle(
                      themeName,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      customColor: accent,
                    ),
                  ),
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyStyle(
                      themeName,
                      fontSize: 10.5,
                      customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.58),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, color: accent, size: 20),
          ],
        ),
      ),
    );
  }

  void _showCurrencySearchSheet(
    String currentValue,
    List<String> list,
    String themeName,
    Color accent,
    ValueChanged<String> onSelected,
  ) {
    String searchQuery = "";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final filteredList = list.where((code) {
              final name = (_currencyNames[code] ?? '').toLowerCase();
              final q = searchQuery.toLowerCase();
              return code.toLowerCase().contains(q) || name.contains(q);
            }).toList();

            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.68,
                decoration: BoxDecoration(
                  color: AppTheme.getElevatedSurfaceColor(themeName),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(top: AppTheme.getBorderSide(themeName)),
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(top: 12, bottom: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.getSubtleTextColor(themeName, alpha: 0.25),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Text(
                        "SELECT CURRENCY",
                        style: AppTextStyles.headerStyle(themeName, fontSize: 15, letterSpacing: 1.4),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                        child: TextField(
                          autofocus: true,
                          style: AppTextStyles.bodyStyle(themeName),
                          decoration: InputDecoration(
                            hintText: "Search code or country (e.g. INR, EUR)...",
                            hintStyle: TextStyle(
                              color: AppTheme.getSubtleTextColor(themeName, alpha: 0.42),
                            ),
                            prefixIcon: Icon(Icons.search_rounded, color: accent),
                            filled: true,
                            fillColor: AppTheme.getSurfaceColor(themeName, alpha: 0.65),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: AppTheme.getBorderSide(themeName),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(color: accent, width: 1.4),
                            ),
                          ),
                          onChanged: (val) => setSheetState(() => searchQuery = val),
                        ),
                      ),
                      Expanded(
                        child: filteredList.isEmpty
                            ? Center(
                                child: Text(
                                  "No currencies match \"$searchQuery\"",
                                  style: AppTextStyles.bodyStyle(
                                    themeName,
                                    customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.5),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                itemCount: filteredList.length,
                                itemBuilder: (context, idx) {
                                  final code = filteredList[idx];
                                  final fullName = _currencyNames[code] ?? '';
                                  final isSelected = code == currentValue;

                                  return Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? accent.withValues(alpha: 0.12)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: ListTile(
                                      leading: Container(
                                        width: 46,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: accent.withValues(alpha: isSelected ? 0.22 : 0.08),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          code,
                                          style: AppTextStyles.monoStyle(
                                            themeName,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            customColor: isSelected
                                                ? accent
                                                : AppTheme.getTextColor(themeName),
                                          ),
                                        ),
                                      ),
                                      title: Text(
                                        code,
                                        style: AppTextStyles.bodyStyle(
                                          themeName,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      subtitle: Text(
                                        fullName,
                                        style: AppTextStyles.bodyStyle(
                                          themeName,
                                          fontSize: 12,
                                          customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.6),
                                        ),
                                      ),
                                      trailing: isSelected
                                          ? Icon(Icons.check_circle_rounded, color: accent)
                                          : null,
                                      onTap: () {
                                        HapticHelper.triggerMediumImpact();
                                        onSelected(code);
                                        Navigator.pop(sheetCtx);
                                      },
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
