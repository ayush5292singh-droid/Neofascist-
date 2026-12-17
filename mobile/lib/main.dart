
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const NexusApp());
}

const blue = Color(0xFF477BFF);
const navy = Color(0xFF17243A);
const background = Color(0xFFF4F6FA);

class NexusApp extends StatelessWidget {
  const NexusApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PROJECT NEXUS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
      ),
      home: const NexusHome(),
    );
  }
}

class BusinessTransaction {
  final String title;
  final String category;
  final double amount;
  final bool income;
  final DateTime date;

  BusinessTransaction({
    required this.title,
    required this.category,
    required this.amount,
    required this.income,
    required this.date,
  });
}

class NexusHome extends StatefulWidget {
  const NexusHome({super.key});

  @override
  State<NexusHome> createState() => _NexusHomeState();
}

class _NexusHomeState extends State<NexusHome> {
  int selectedPage = 0;

  final List<BusinessTransaction> transactions = [
    BusinessTransaction(
      title: 'Website project',
      category: 'Sales',
      amount: 28500,
      income: true,
      date: DateTime.now(),
    ),
    BusinessTransaction(
      title: 'Workspace rent',
      category: 'Operations',
      amount: 8500,
      income: false,
      date: DateTime.now(),
    ),
    BusinessTransaction(
      title: 'Consulting',
      category: 'Services',
      amount: 9600,
      income: true,
      date: DateTime.now(),
    ),
  ];

  double get revenue => transactions
      .where((t) => t.income)
      .fold(0, (sum, t) => sum + t.amount);

  double get expenses => transactions
      .where((t) => !t.income)
      .fold(0, (sum, t) => sum + t.amount);

  double get profit => revenue - expenses;

  String money(double value) {
    return '₹${NumberFormat('#,##,###').format(value.round())}';
  }

  Future<void> addTransaction() async {
    final result = await showDialog<BusinessTransaction>(
      context: context,
      builder: (_) => const TransactionDialog(),
    );

    if (result != null) {
      setState(() {
        transactions.insert(0, result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboard(),
      salesPage(),
      inventoryPage(),
      reportsPage(),
      settingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NEXUS',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('You are all caught up!'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: pages[selectedPage],
      floatingActionButton: selectedPage == 0
          ? FloatingActionButton.extended(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              onPressed: addTransaction,
              icon: const Icon(Icons.add),
              label: const Text('Add transaction'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedPage,
        onDestinationSelected: (index) {
          setState(() {
            selectedPage = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.point_of_sale),
            label: 'Sales',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            label: 'Stock',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Business overview',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: navy,
          ),
        ),
        const SizedBox(height: 5),
        const Text('Your business, all in one place.'),
        const SizedBox(height: 22),

        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [navy, Color(0xFF3157A5)],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'NET PROFIT',
                style: TextStyle(
                  color: Colors.white70,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                money(profit),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: metric('Revenue', money(revenue)),
                  ),
                  Expanded(
                    child: metric('Expenses', money(expenses)),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),
        const Text(
          'Performance',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            statCard('Revenue', money(revenue), Icons.trending_up),
            statCard('Expenses', money(expenses), Icons.receipt_long),
            statCard('Profit', money(profit), Icons.ssid_chart),
            statCard(
              'Profit margin',
              revenue == 0
                  ? '0%'
                  : '${(profit / revenue * 100).toStringAsFixed(1)}%',
              Icons.pie_chart_outline,
            ),
          ],
        ),

        const SizedBox(height: 24),
        const Text(
          'Recent transactions',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),

        ...transactions.map(
          (transaction) => transactionTile(transaction),
        ),
      ],
    );
  }

  Widget metric(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: blue, size: 26),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: navy,
            ),
          ),
          Text(title, style: const TextStyle(color: Colors.blueGrey)),
        ],
      ),
    );
  }

  Widget transactionTile(BusinessTransaction t) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: t.income
              ? Colors.green.shade50
              : Colors.orange.shade50,
          child: Icon(
            t.income ? Icons.south_west : Icons.north_east,
            color: t.income ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(t.title),
        subtitle: Text(t.category),
        trailing: Text(
          '${t.income ? '+' : '-'}${money(t.amount)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: t.income ? Colors.green : Colors.orange,
          ),
        ),
      ),
    );
  }

  Widget salesPage() {
    return simplePage(
      'Sales centre',
      'Recorded revenue: ${money(revenue)}',
      'Use the Overview screen to add a new sale as an income transaction.',
      Icons.point_of_sale,
    );
  }

  Widget inventoryPage() {
    return simplePage(
      'Inventory centre',
      'Product management',
      'Product catalogue, stock movements and low-stock alerts are planned for the next module.',
      Icons.inventory_2,
    );
  }

  Widget reportsPage() {
    return simplePage(
      'Business reports',
      'Net profit: ${money(profit)}',
      'Revenue: ${money(revenue)}\nExpenses: ${money(expenses)}\nProfit margin: ${revenue == 0 ? '0%' : '${(profit / revenue * 100).toStringAsFixed(1)}%'}',
      Icons.analytics,
    );
  }

  Widget settingsPage() {
    return simplePage(
      'NEXUS Premium',
      '₹99/month planned subscription',
      'Premium subscription payments are not connected in this development build.',
      Icons.workspace_premium,
    );
  }

  Widget simplePage(
    String title,
    String heading,
    String description,
    IconData icon,
  ) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: navy,
          ),
        ),
        const SizedBox(height: 20),
        Card(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 35, color: blue),
                const SizedBox(height: 16),
                Text(
                  heading,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 10),
                Text(description),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class TransactionDialog extends StatefulWidget {
  const TransactionDialog({super.key});

  @override
  State<TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<TransactionDialog> {
  final title = TextEditingController();
  final amount = TextEditingController();

  bool income = true;
  String category = 'Sales';

  @override
  void dispose() {
    title.dispose();
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add transaction'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Income')),
                ButtonSegment(value: false, label: Text('Expense')),
              ],
              selected: {income},
              onSelectionChanged: (v) {
                setState(() => income = v.first);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount in INR',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: [
                'Sales',
                'Services',
                'Operations',
                'Rent',
                'Software',
                'Marketing',
                'Other',
              ].map((v) {
                return DropdownMenuItem(value: v, child: Text(v));
              }).toList(),
              onChanged: (v) {
                setState(() => category = v ?? 'Other');
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final value = double.tryParse(amount.text.trim());

            if (title.text.trim().isEmpty ||
                value == null ||
                value <= 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Enter a valid description and amount.'),
                ),
              );
              return;
            }

            Navigator.pop(
              context,
              BusinessTransaction(
                title: title.text.trim(),
                category: category,
                amount: value,
                income: income,
                date: DateTime.now(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
