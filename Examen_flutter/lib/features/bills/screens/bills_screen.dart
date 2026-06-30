import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/bills_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/bill.dart';

class BillsScreen extends StatefulWidget {
  const BillsScreen({super.key});

  @override
  State<BillsScreen> createState() => _BillsScreenState();
}

class _BillsScreenState extends State<BillsScreen> {
  final _refController = TextEditingController();
  bool _searched = false;

  @override
  void dispose() {
    _refController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final ref = _refController.text.trim();
    if (ref.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entrez une référence ou un numéro de contrat')),
      );
      return;
    }
    setState(() => _searched = true);
    await context.read<BillsProvider>().loadBills(ref);
  }

  Future<void> _paySelected() async {
    final prov = context.read<BillsProvider>();
    if (prov.selectedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sélectionnez au moins une facture')),
      );
      return;
    }

    final total = prov.totalSelected;
    final count = prov.selectedIds.length;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer le paiement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$count facture${count > 1 ? 's' : ''} sélectionnée${count > 1 ? 's' : ''}'),
            const SizedBox(height: 8),
            Text(
              'Total : ${Formatters.amount(total)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Payer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final phone = context.read<AuthProvider>().phone!;
    final success = await context.read<BillsProvider>().paySelected(phone);

    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paiement effectué avec succès !'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
    } else {
      final err = context.read<BillsProvider>().error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err ?? 'Erreur lors du paiement'),
          backgroundColor: const Color(0xFFC62828),
        ),
      );
      context.read<BillsProvider>().resetStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<BillsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paiement de factures')),
      body: Column(
        children: [
          _buildTopSection(prov),
          if (_searched) _buildBillsList(prov),
          if (_searched && prov.selectedIds.isNotEmpty)
            _buildPayBar(prov),
        ],
      ),
    );
  }

  Widget _buildTopSection(BillsProvider prov) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Fournisseur',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: BillsProvider.providers.map((p) {
                final selected = prov.selectedProvider == p;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(p),
                    selected: selected,
                    selectedColor: const Color(0xFF1B5E20),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      context.read<BillsProvider>().selectProvider(p);
                      setState(() => _searched = false);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _refController,
                  keyboardType: TextInputType.text,
                  decoration: const InputDecoration(
                    labelText: 'Référence / Numéro de contrat',
                    hintText: 'Ex: 1234567',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onSubmitted: (_) => _search(),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: prov.isLoading ? null : _search,
                child: const Text('Rechercher'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillsList(BillsProvider prov) {
    if (prov.isLoading) {
      return const Expanded(
          child: Center(child: CircularProgressIndicator()));
    }

    if (prov.error != null) {
      return Expanded(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              prov.error!,
              style: const TextStyle(color: Color(0xFFC62828)),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    if (prov.bills.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text('Aucune facture trouvée pour cette référence',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center),
        ),
      );
    }

    return Expanded(
      child: Column(
        children: [
          CheckboxListTile(
            value: prov.allSelected,
            onChanged: (_) => context.read<BillsProvider>().toggleAll(),
            title: Text(
              'Tout sélectionner (${prov.bills.length})',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: const Color(0xFF1B5E20),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: prov.bills.length,
              itemBuilder: (_, i) => _BillCheckTile(
                bill: prov.bills[i],
                isSelected: prov.selectedIds.contains(prov.bills[i].id),
                onToggle: () =>
                    context.read<BillsProvider>().toggleBill(prov.bills[i].id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayBar(BillsProvider prov) {
    final count = prov.selectedIds.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, -2))
        ],
      ),
      child: ElevatedButton(
        onPressed: prov.isLoading ? null : _paySelected,
        style:
            ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        child: prov.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white))
            : Text(
                'Payer $count facture${count > 1 ? 's' : ''} — ${Formatters.amount(prov.totalSelected)}'),
      ),
    );
  }
}

class _BillCheckTile extends StatelessWidget {
  final Bill bill;
  final bool isSelected;
  final VoidCallback onToggle;

  const _BillCheckTile({
    required this.bill,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (_) => onToggle(),
        activeColor: const Color(0xFF1B5E20),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          '${bill.provider} — ${bill.reference}',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (bill.clientName.isNotEmpty)
              Text(bill.clientName,
                  style:
                      const TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              Formatters.amount(bill.amount),
              style: const TextStyle(
                color: Color(0xFF1B5E20),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
        isThreeLine: bill.clientName.isNotEmpty,
      ),
    );
  }
}
