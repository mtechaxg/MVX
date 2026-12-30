
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const Color mvxBlue = Color(0xFF1769E0);
const Color mvxDark = Color(0xFF14233B);
const Color mvxBackground = Color(0xFFF4F7FC);

void main() {
  runApp(const MVXApp());
}

class MVXApp extends StatelessWidget {
  const MVXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MICROVERSE',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: mvxBackground,
        colorScheme: ColorScheme.fromSeed(seedColor: mvxBlue),
      ),
      home: const HomePage(),
    );
  }
}

class MarketItem {
  final String id;
  final String name;
  final String symbol;

  const MarketItem(this.id, this.name, this.symbol);
}

const List<MarketItem> currencies = [
  MarketItem('USD', 'US Dollar', '\$'),
  MarketItem('PKR', 'Pakistani Rupee', 'Rs'),
  MarketItem('EUR', 'Euro', '€'),
  MarketItem('GBP', 'British Pound', '£'),
  MarketItem('INR', 'Indian Rupee', '₹'),
  MarketItem('AED', 'UAE Dirham', 'د.إ'),
  MarketItem('SAR', 'Saudi Riyal', '﷼'),
  MarketItem('CAD', 'Canadian Dollar', 'C\$'),
  MarketItem('AUD', 'Australian Dollar', 'A\$'),
  MarketItem('JPY', 'Japanese Yen', '¥'),
  MarketItem('CNY', 'Chinese Yuan', '¥'),
  MarketItem('CHF', 'Swiss Franc', 'Fr'),
  MarketItem('BDT', 'Bangladeshi Taka', '৳'),
  MarketItem('MYR', 'Malaysian Ringgit', 'RM'),
  MarketItem('TRY', 'Turkish Lira', '₺'),
];

const List<MarketItem> coins = [
  MarketItem('bitcoin', 'Bitcoin', 'BTC'),
  MarketItem('ethereum', 'Ethereum', 'ETH'),
  MarketItem('tether', 'Tether', 'USDT'),
  MarketItem('binancecoin', 'BNB', 'BNB'),
  MarketItem('solana', 'Solana', 'SOL'),
  MarketItem('ripple', 'XRP', 'XRP'),
  MarketItem('usd-coin', 'USD Coin', 'USDC'),
  MarketItem('dogecoin', 'Dogecoin', 'DOGE'),
  MarketItem('cardano', 'Cardano', 'ADA'),
  MarketItem('tron', 'TRON', 'TRX'),
  MarketItem('avalanche-2', 'Avalanche', 'AVAX'),
  MarketItem('chainlink', 'Chainlink', 'LINK'),
  MarketItem('polkadot', 'Polkadot', 'DOT'),
  MarketItem('litecoin', 'Litecoin', 'LTC'),
  MarketItem('shiba-inu', 'Shiba Inu', 'SHIB'),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String section = '';
  String search = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'MICROVERSE',
          style: TextStyle(
            color: mvxDark,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: section.isEmpty ? homeScreen() : listScreen(),
    );
  }

  Widget homeScreen() {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 35),
          const Text(
            'Welcome to MVX',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.bold,
              color: mvxDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Explore currencies and digital coins.',
            style: TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 35),
          homeButton(
            'CURRENCIES',
            Icons.currency_exchange,
            () => openSection('CURRENCIES'),
          ),
          const SizedBox(height: 18),
          homeButton(
            'COINS',
            Icons.monetization_on,
            () => openSection('COINS'),
          ),
          const Spacer(),
          const Center(
            child: Text(
              'MICROVERSE • MVX',
              style: TextStyle(color: Colors.blueGrey),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void openSection(String value) {
    setState(() {
      section = value;
      search = '';
    });
  }

  Widget homeButton(
    String title,
    IconData icon,
    VoidCallback action,
  ) {
    return SizedBox(
      width: double.infinity,
      height: 90,
      child: ElevatedButton(
        onPressed: action,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: mvxBlue,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 32),
            const SizedBox(width: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios),
          ],
        ),
      ),
    );
  }

  Widget listScreen() {
    final source = section == 'COINS' ? coins : currencies;

    final filtered = source.where((item) {
      final query = search.toLowerCase();
      return item.name.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query) ||
          item.symbol.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              IconButton(
                onPressed: () => setState(() => section = ''),
                icon: const Icon(Icons.arrow_back),
              ),
              Text(
                section,
                style: const TextStyle(
                  color: mvxDark,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => setState(() => search = value),
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            itemCount: filtered.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              indent: 18,
              endIndent: 18,
            ),
            itemBuilder: (context, index) {
              final item = filtered[index];

              return ListTile(
                title: Text(
                  item.name,
                  style: const TextStyle(
                    color: mvxDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(item.symbol),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: mvxBlue,
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        item: item,
                        isCoin: section == 'COINS',
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class DetailPage extends StatefulWidget {
  final MarketItem item;
  final bool isCoin;

  const DetailPage({
    super.key,
    required this.item,
    required this.isCoin,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool loading = true;
  String error = '';
  String priceUSD = '--';
  String pricePKR = '--';

  String period = '7';
  List<double> graphValues = [];
  List<String> graphDates = [];

  static const Map<String, int> periodDays = {
    '24H': 1,
    '7D': 7,
    '30D': 30,
    '1Y': 365,
  };

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      loading = true;
      error = '';
      graphValues = [];
      graphDates = [];
    });

    try {
      if (widget.isCoin) {
        await loadCoin();
      } else {
        await loadCurrency();
      }
    } catch (e) {
      error = 'Data load nahi ho saka. Internet ya API limit check karein.';
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> loadCoin() async {
    final priceUri = Uri.https(
      'api.coingecko.com',
      '/api/v3/simple/price',
      {
        'ids': widget.item.id,
        'vs_currencies': 'usd,pkr',
      },
    );

    final priceResponse = await http.get(priceUri);

    if (priceResponse.statusCode != 200) {
      throw Exception('Coin price request failed');
    }

    final priceData = jsonDecode(priceResponse.body);
    final coinData = priceData[widget.item.id];

    if (coinData == null) {
      throw Exception('Coin price unavailable');
    }

    priceUSD = '\$${coinData['usd']}';
    pricePKR = 'Rs ${coinData['pkr']}';

    final days = period == 'ALL'
        ? 'max'
        : periodDays[period].toString();

    final chartUri = Uri.https(
      'api.coingecko.com',
      '/api/v3/coins/${widget.item.id}/market_chart',
      {
        'vs_currency': 'usd',
        'days': days,
      },
    );

    final chartResponse = await http.get(chartUri);

    if (chartResponse.statusCode != 200) {
      throw Exception('Coin chart request failed');
    }

    final chartData = jsonDecode(chartResponse.body);
    final prices = chartData['prices'] as List;

    graphValues = [];
    graphDates = [];

    for (final point in prices) {
      graphValues.add((point[1] as num).toDouble());

      final date = DateTime.fromMillisecondsSinceEpoch(
        (point[0] as num).toInt(),
      );

      graphDates.add('${date.day}/${date.month}/${date.year}');
    }
  }

  Future<void> loadCurrency() async {
    final now = DateTime.now();
    final start = switch (period) {
      '24H' => now.subtract(const Duration(days: 1)),
      '7D' => now.subtract(const Duration(days: 7)),
      '30D' => now.subtract(const Duration(days: 30)),
      '1Y' => now.subtract(const Duration(days: 365)),
      _ => DateTime(1999, 1, 1),
    };

    final from = '${start.year.toString().padLeft(4, '0')}-'
        '${start.month.toString().padLeft(2, '0')}-'
        '${start.day.toString().padLeft(2, '0')}';

    final to = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    final selected = widget.item.id;

    final latestUri = Uri.https(
      'api.frankfurter.app',
      '/latest',
      {
        'from': 'USD',
        'to': selected == 'USD' ? 'PKR' : '$selected,PKR',
      },
    );

    final latestResponse = await http.get(latestUri);

    if (latestResponse.statusCode != 200) {
      throw Exception('Currency rate request failed');
    }

    final latestData = jsonDecode(latestResponse.body);
    final latestRates = latestData['rates'] as Map<String, dynamic>;

    if (selected == 'USD') {
      priceUSD = '1 USD';
      pricePKR = 'Rs ${latestRates['PKR'] ?? '--'}';
    } else {
      final selectedRate = latestRates[selected];

      if (selectedRate == null) {
        throw Exception('Selected currency unavailable');
      }

      priceUSD = '1 USD = $selectedRate $selected';

      final pkrRate = latestRates['PKR'];
      final reverse = pkrRate / selectedRate;

      pricePKR = '1 $selected = Rs ${reverse.toStringAsFixed(4)}';
    }

    if (selected == 'USD') {
      final pkr = latestRates['PKR'];
      priceUSD = '1 USD = 1 USD';
      pricePKR = '1 USD = Rs $pkr';
    }

    final chartUri = Uri.https(
      'api.frankfurter.app',
      '/$from..$to',
      {
        'from': 'USD',
        'to': selected,
      },
    );

    final chartResponse = await http.get(chartUri);

    if (chartResponse.statusCode != 200) {
      throw Exception('Currency historical data unavailable');
    }

    final chartData = jsonDecode(chartResponse.body);
    final rates = chartData['rates'] as Map<String, dynamic>;

    graphValues = [];
    graphDates = [];

    final dates = rates.keys.toList()..sort();

    for (final date in dates) {
      final dayRates = rates[date] as Map<String, dynamic>;
      final value = dayRates[selected];

      if (value is num) {
        graphDates.add(date);
        graphValues.add(value.toDouble());
      }
    }

    if (graphValues.isEmpty) {
      throw Exception('No historical currency data');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(
          widget.item.name,
          style: const TextStyle(
            color: mvxDark,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Text(
                  widget.item.symbol,
                  style: const TextStyle(
                    color: mvxBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'CURRENT RATE',
                  style: TextStyle(
                    color: Colors.blueGrey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  priceUSD,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: mvxDark,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  pricePKR,
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'HISTORICAL PRICE GRAPH',
                  style: TextStyle(
                    color: mvxDark,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 7,
                  children: [
                    filterButton('24H'),
                    filterButton('7D'),
                    filterButton('30D'),
                    filterButton('1Y'),
                    filterButton('ALL'),
                  ],
                ),
                const SizedBox(height: 20),
                if (error.isNotEmpty)
                  Text(
                    error,
                    style: const TextStyle(color: Colors.red),
                  ),
                if (graphValues.length >= 2)
                  Container(
                    height: 220,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: CustomPaint(
                      painter: LineGraphPainter(graphValues),
                      child: const SizedBox.expand(),
                    ),
                  )
                else
                  Container(
                    height: 160,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Graph data not available',
                      style: TextStyle(color: Colors.blueGrey),
                    ),
                  ),
                const SizedBox(height: 12),
                if (graphDates.isNotEmpty)
                  Text(
                    'Data points: ${graphValues.length}   '
                    'From: ${graphDates.first}   '
                    'To: ${graphDates.last}',
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 11,
                    ),
                  ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: loadData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh data'),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Market information only. Rates may be delayed or limited '
                  'by the data provider.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
            ),
    );
  }

  Widget filterButton(String value) {
    return ChoiceChip(
      label: Text(value),
      selected: period == value,
      onSelected: (_) {
        setState(() => period = value);
        loadData();
      },
    );
  }
}

class LineGraphPainter extends CustomPainter {
  final List<double> values;

  LineGraphPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2 || size.width <= 0 || size.height <= 0) {
      return;
    }

    final minimum = values.reduce((a, b) => a < b ? a : b);
    final maximum = values.reduce((a, b) => a > b ? a : b);
    final range = maximum - minimum;

    final linePaint = Paint()
      ..color = mvxBlue
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final gridPaint = Paint()
      ..color = const Color(0xFFE7EDF5)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = i * size.width / (values.length - 1);

      final y = range == 0
          ? size.height / 2
          : size.height -
              ((values[i] - minimum) / range) * size.height;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant LineGraphPainter oldDelegate) {
    return oldDelegate.values != values;
  }
}
