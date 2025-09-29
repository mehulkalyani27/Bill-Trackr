import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/widgets/live_date_time_row.dart';
import '../../domain/entities/card_entity.dart';
import '../blocs/card_bloc/card_bloc.dart';
import '../blocs/card_bloc/card_event.dart';
import '../blocs/card_bloc/card_state.dart';
import 'login_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Bill Trackr"),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              icon: const Icon(Icons.power_settings_new_outlined),
              onPressed: () async {
                await AuthService().signOut();
                if(!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => LoginPage()),
                      (Route<dynamic> route) => false, // Remove all previous routes
                );
              },
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Trigger reload from bloc
          context.read<CardBloc>().add(LoadCards());
          // Wait until the cards are loaded
          await context.read<CardBloc>().stream.firstWhere(
            (state) => state is! CardLoading,
          ); // Wait until loading finishes
        },
        child: BlocBuilder<CardBloc, CardState>(
          builder: (context, state) {
            if (state is CardLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is CardLoaded) {
              final cards = state.cards;
              if (cards.isEmpty) return const Center(child: Text("No cards found"));

              // Sort by max days left to billing
              final sorted = [...cards]
                ..sort(
                  (a, b) => b.daysLeftToBilling.compareTo(a.daysLeftToBilling),
                );

              // Maximum days left for reference in progress
              final maxDaysLeft = sorted
                  .map((c) => c.daysLeftToBilling)
                  .reduce((a, b) => a > b ? a : b);

              // Recommended: all cards with max days left
              late final List<CardEntity> recommendedCards;
              late final List<CardEntity> restCards;

              if (sorted.length == 1) {
                recommendedCards = sorted; // Only one card, make it recommended
                restCards = []; // No rest cards
              } else {
                recommendedCards = sorted
                    .where((c) => c.daysLeftToBilling == maxDaysLeft)
                    .toList();
                restCards = sorted
                    .where((c) => c.daysLeftToBilling < maxDaysLeft)
                    .toList();
              }
              return SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LiveDateTimeRow(),
                    const SizedBox(height: 20),

                    // Recommended Cards
                    if (recommendedCards.isNotEmpty) ...[
                      Text(
                        "Recommended Cards",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Column(
                        children: recommendedCards
                            .map(
                              (card) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildCreditCard(card),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Rest Cards
                    if (restCards.isNotEmpty) ...[
                      Text(
                        "Other Cards",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Column(
                        children: restCards
                            .map(
                              (card) => Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildCreditCard(card),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              );
            } else if (state is CardError) {
              return Center(child: Text("Error: ${state.message}"));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildCreditCard(CardEntity card) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xFF1E1E2C), Color(0xFF2D2D44)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((0.5 * 255).toInt()),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              // Circular Progress Indicator
              SizedBox(
                width: 70,
                height: 70,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: card.progress,
                      strokeWidth: 6,
                      backgroundColor: Colors.grey[800],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.greenAccent,
                      ),
                    ),
                    Center(
                      child: Text(
                        "${card.daysLeftToPayment} d",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),

              // Card Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${card.bankName} •••• ${card.last4Digits}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Credit Cycle: ${DateFormat('dd MMM').format(card.creditCycleStart)} - ${DateFormat('dd MMM yyyy').format(card.creditCycleEnd)}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      "Payment Due: ${DateFormat('dd MMM yyyy').format(card.paymentDueDate)}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Optional User Label
        if (card.user != null && card.user!.isNotEmpty)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                card.user!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
