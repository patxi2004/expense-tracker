import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:expense_tracker/features/expenses/presentation/expenses_page.dart';
import 'package:expense_tracker/services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/features/expenses/domain/expense.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:expense_tracker/features/expenses/presentation/add_expense_form.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = [
      const DashboardTab(key: ValueKey('dashboard')),
      const ExpensesPage(),
      const Center(child: Text('Profile / Settings placeholder')),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarColor: Theme.of(context).primaryColor,
        systemNavigationBarIconBrightness: Brightness.light,
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Container(
        color: Theme.of(context).primaryColor,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: 80 + bottomPadding),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _tabs[_currentIndex],
              ),
            ),
          ),
          floatingActionButton: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom + 80),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddExpenseForm()),
                );
              },
              elevation: 4.0,
              child: const Icon(Icons.add),
            ),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
          bottomNavigationBar: Container(
            margin: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
            child: CurvedNavigationBar(
              index: _currentIndex,
              height: 65.0,
              backgroundColor: Colors.transparent,
              color: Theme.of(context).primaryColor,
              buttonBackgroundColor: Theme.of(context).colorScheme.secondary,
              animationDuration: const Duration(milliseconds: 300),
              animationCurve: Curves.easeInOut,
              letIndexChange: (index) => true,
              items: const <Widget>[
                Icon(Icons.dashboard, size: 30, color: Colors.white),
                Icon(Icons.list, size: 30, color: Colors.white),
                Icon(Icons.person, size: 30, color: Colors.white),
              ],
              onTap: (i) => setState(() => _currentIndex = i),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;

  const _SummaryCard({required this.title, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            Text(amount, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  Future<void> _refresh() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseService.instance.currentUser?.uid;
    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view dashboard')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: _SummaryCard(title: 'Total', amount: '—')),
                  const SizedBox(width: 12),
                  Expanded(child: _SummaryCard(title: 'This month', amount: '—')),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Container(
                  height: 160,
                  alignment: Alignment.center,
                  child: const Text('Monthly chart placeholder'),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  child: const Text('Category breakdown placeholder'),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Recent transactions', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseService.instance
                    .expensesCollection(userId)
                    .orderBy('date', descending: true)
                    .limit(10)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Center(child: Text('No recent transactions')),
                    );
                  }

                  final expenses = docs.map((d) {
                    final data = d.data();
                    final mapWithId = {...data, 'id': d.id};
                    return Expense.fromMap(mapWithId);
                  }).toList();

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: expenses.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final e = expenses[index];
                      return ListTile(
                        title: Text(e.title),
                        subtitle: Text(e.category),
                        trailing: Text('\$${e.amount.toStringAsFixed(2)}'),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}