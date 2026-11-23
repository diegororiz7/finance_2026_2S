// ignore_for_file: unused_import, unused_local_variable, unused_element, dead_code

import 'package:finance_2026_2s/pages/finances_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard de Finanças'),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Finances')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Erro ao carregar dados: ${snapshot.error}');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          double entradas = 0;
          double saidas = 0;
          Map<String, double> categorias = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;

            final value = (data['value'] as num?)?.toDouble() ?? 0;
            final type = data['type'] ?? 'saida';

            if (type == 'entrada') {
              entradas += value;
            } else {
              saidas += value;

              final category = data['category'] ?? 'Outros';

              categorias[category] = (categorias[category] ?? 0) + value;
            }
          }

          final saldo = entradas - saidas;
          final maiorValor = entradas > saidas ? entradas : saidas;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Resumo financeiro',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text('${docs.length} movimentações encontradas'),
                const SizedBox(height: 20),
                _cardSaldo(
                  'Saldo',
                  saldo,
                  saldo > 0 ? Colors.green : Colors.red,
                  Icons.account_balance_wallet,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _card(
                        'Entradas',
                        entradas,
                        Colors.green,
                        Icons.trending_up,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _card(
                        'Saídas',
                        saidas,
                        Colors.red,
                        Icons.trending_down,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'Comparativo',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                _bar('Entradas', entradas, maiorValor, Colors.green),
                const SizedBox(height: 12),
                _bar('Saídas', saidas, maiorValor, Colors.red),
                const SizedBox(height: 12),
                Text(
                  'Despesas por categoria',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                if (categorias.isEmpty)
                  const Text('Nenhuma despesa encontrada')
                else
                  ...categorias.entries.map((item) {
                    final maiorCategoria = categorias.values.reduce(
                      (a, b) => a > b ? a : b,
                    );

                    return _bar(
                      item.key,
                      item.value,
                      maiorCategoria,
                      Colors.blue,
                      icone: _iconeCategoria(item.key),
                    );
                  }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const FinancesPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Ver movimentações'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  //Componente do saldo
  Widget _cardSaldo(String titulo, double valor, Color cor, IconData icone) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icone, color: cor, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo, style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 6),
                  Text(
                    'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: cor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Componente de ícone por categoria
  IconData _iconeCategoria(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'educação':
      case 'educacao':
        return Icons.school;
      case 'saúde':
      case 'saude':
        return Icons.local_hospital;
      case 'alimentação':
      case 'alimentacao':
        return Icons.restaurant;
      case 'lazer':
        return Icons.sports_esports;
      default:
        return Icons.category;
    }
  }

  //Componente de card (entradas e saídas)
  Widget _card(String titulo, double valor, Color cor, IconData icone) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, color: cor, size: 28),
            const SizedBox(height: 8),
            Text(titulo),
            const SizedBox(height: 4),
            Text(
              'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: cor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //Componente de gráfico de barras
  Widget _bar(
    String titulo,
    double valor,
    double maximo,
    Color cor, {
    IconData? icone,
  }) {
    final percentual = maximo > 0 ? valor / maximo : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icone != null) ...[
              Icon(icone, color: cor, size: 20),
              const SizedBox(height: 8),
            ],
            Expanded(child: Text(titulo)),
            Text('R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}'),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: percentual,
          minHeight: 10,
          color: cor,
          backgroundColor: Colors.grey.shade300,
        ),
      ],
    );
  }
}
