import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/bloc/language/language_cubit.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/l10n/app_translations.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/widgets/pickc_app_bar.dart';
import '../../../../core/widgets/pickc_card.dart';
import '../../data/models/driver_invoice.dart';
import '../../data/repositories/accounts_repository.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  // 0=All, 1=Cash(1100), 2=Online(1102), 3=Credit(1101)
  int _selectedFilter = 0;

  List<String> get _filters => [
        AppStrings.all.tr,
        AppStrings.cash.tr,
        AppStrings.online.tr,
        AppStrings.credit.tr,
      ];

  List<DriverInvoice> _allInvoices = [];
  DriverSummary? _summary;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = context.read<AccountsRepository>();
      final storage = context.read<StorageService>();
      final driverId = await storage.getUserId() ?? '';
      final summary = await repo.getDriverSummary(driverId);
      final invoices = await repo.getDriverInvoices(driverId);
      setState(() {
        _summary = summary;
        _allInvoices = invoices;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  List<DriverInvoice> get _filtered {
    switch (_selectedFilter) {
      case 1: // Cash
        return _allInvoices.where((i) => i.paymentType == 1).toList();
      case 2: // Online/UPI
        return _allInvoices.where((i) => i.paymentType == 2).toList();
      case 3: // Wallet/Credit
        return _allInvoices.where((i) => i.paymentType == 3).toList();
      default: // All
        return _allInvoices;
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<LanguageCubit>();
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: PickCAppBar(
        title: AppStrings.accounts,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentYellow))
          : _error != null
              ? _buildError()
              : SafeArea(
                  child: Column(
                    children: [
                      _buildSummaryCard(),
                      _buildFilterChips(),
                      const SizedBox(height: 12),
                      Expanded(child: _buildInvoiceList()),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.accentRed, size: 40),
          const SizedBox(height: 12),
          Text(
            _error!,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _load,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final s = _summary;
    final total = s?.todaySummary ?? 0.0;
    final count = s?.todayBookings ?? 0;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: PickCCard(
        backgroundColor: AppColors.accentYellow.withValues(alpha: 0.08),
        borderColor: AppColors.accentYellow.withValues(alpha: 0.3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.thisMonth.tr,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        AppStrings.rupeeSymbol,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accentYellow,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        total.toStringAsFixed(0),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accentYellow,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.bgSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    AppStrings.trips.tr,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: FilterChip(
            label: Text(_filters[i]),
            selected: _selectedFilter == i,
            onSelected: (_) => setState(() => _selectedFilter = i),
            backgroundColor: AppColors.bgCard,
            selectedColor: AppColors.accentYellow,
            labelStyle: TextStyle(
              color: _selectedFilter == i
                  ? AppColors.textOnYellow
                  : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            side: BorderSide(
              color: _selectedFilter == i
                  ? AppColors.accentYellow
                  : AppColors.divider,
            ),
            checkmarkColor: AppColors.textOnYellow,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        ),
      ),
    );
  }

  Widget _buildInvoiceList() {
    final items = _filtered;

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined,
                color: AppColors.textHint, size: 40),
            const SizedBox(height: 12),
            Text(
              _selectedFilter == 0
                  ? 'No trips found'
                  : 'No ${_filters[_selectedFilter]} trips found',
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => _buildInvoiceCard(items[i]),
    );
  }

  Widget _buildInvoiceCard(DriverInvoice invoice) {
    return PickCCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.accentYellow,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  invoice.bookingNo.isNotEmpty
                      ? '#${invoice.bookingNo}'
                      : '#${invoice.tripID}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${_formatDate(invoice.tripDate)} · ${invoice.paymentLabel}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (invoice.locationFrom.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    invoice.locationFrom,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textHint),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Text(
            '${AppStrings.rupeeSymbol}${invoice.totalAmount.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
