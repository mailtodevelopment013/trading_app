class Stock {
  const Stock({
    required this.symbol,
    required this.name,
    required this.basePricePaise,
  });
  final String symbol;
  final String name;
  final int basePricePaise;
}

const kStocks = <Stock>[
  Stock(
    symbol: 'RELIANCE',
    name: 'Reliance Industries',
    basePricePaise: 285045,
  ),
  Stock(
    symbol: 'TCS',
    name: 'Tata Consultancy Services',
    basePricePaise: 405020,
  ),
  Stock(symbol: 'INFY', name: 'Infosys', basePricePaise: 185010),
  Stock(symbol: 'HDFCBANK', name: 'HDFC Bank', basePricePaise: 172035),
  Stock(symbol: 'ICICIBANK', name: 'ICICI Bank', basePricePaise: 125060),
  Stock(symbol: 'SBIN', name: 'State Bank of India', basePricePaise: 82045),
  Stock(symbol: 'ITC', name: 'ITC', basePricePaise: 41015),
  Stock(symbol: 'LT', name: 'Larsen & Toubro', basePricePaise: 365070),
  Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel', basePricePaise: 165025),
  Stock(symbol: 'AXISBANK', name: 'Axis Bank', basePricePaise: 118040),
];

final _bySymbol = {for (final s in kStocks) s.symbol: s};
Stock stockOf(String symbol) => _bySymbol[symbol]!;
