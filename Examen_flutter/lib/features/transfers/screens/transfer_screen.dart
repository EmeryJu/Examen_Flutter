import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transfer_provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../../core/utils/formatters.dart';
import '../widgets/num_pad.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _toController = TextEditingController();
  String _amount = '0';

  @override
  void dispose() {
    _toController.dispose();
    super.dispose();
  }

  void _onNumInput(String key) {
    setState(() {
      if (key == 'DEL') {
        _amount = _amount.length > 1
            ? _amount.substring(0, _amount.length - 1)
            : '0';
      } else if (key == '.' && _amount.contains('.')) {
      } else if (_amount == '0' && key != '.') {
        _amount = key;
      } else if (_amount.length < 12) {
        _amount += key;
      }
    });
  }

  Future<void> _submit() async {
    final toPhone = _toController.text.trim();
    final amount = double.tryParse(_amount) ?? 0;

    if (toPhone.isEmpty) {
      _snack('Entrez un numéro destinataire');
      return;
    }
    if (toPhone.length < 8) {
      _snack('Numéro destinataire invalide');
      return;
    }
    if (amount <= 0) {
      _snack('Montant invalide');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer le transfert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vous allez envoyer :'),
            const SizedBox(height: 12),
            _ConfirmRow(label: 'Montant', value: Formatters.amount(amount)),
            _ConfirmRow(
                label: 'Destinataire', value: Formatters.phone(toPhone)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final fromPhone = context.read<AuthProvider>().phone!;
    await context.read<TransferProvider>().transfer(fromPhone, toPhone, amount);

    if (!mounted) return;
    final provider = context.read<TransferProvider>();

    if (provider.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transfert effectué avec succès !'),
          backgroundColor: Color(0xFF2E7D32),
        ),
      );
      Navigator.pop(context);
    } else if (provider.error != null) {
      _snack(provider.error!);
      provider.reset();
    }
  }

  void _snack(String msg, {bool error = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            error ? const Color(0xFFC62828) : const Color(0xFF2E7D32),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Envoyer de l'argent")),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _toController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Numéro destinataire',
                      hintText: 'Ex: 0700000000',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Montant à envoyer',
                          style: TextStyle(color: Colors.white70, fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          Formatters.amount(double.tryParse(_amount) ?? 0),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          NumPad(onInput: _onNumInput),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Consumer<TransferProvider>(
              builder: (_, p, _) => ElevatedButton(
                onPressed: p.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48)),
                child: p.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Continuer'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  final String label;
  final String value;
  const _ConfirmRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
