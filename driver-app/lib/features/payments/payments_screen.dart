import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/api_client.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/parsers.dart';
import '../../shared/widgets/card_surface.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/error_card.dart';
import '../../shared/widgets/loading_cards.dart';
import '../shell/shell_controller.dart';
import 'opay/opay_checkout_page.dart';
import 'payment_amount_sheet.dart';
import 'widgets/payment_segments.dart';
import 'widgets/payments_header.dart';
import 'widgets/opay_payment_history.dart';
import 'widgets/remittance_list.dart';
import 'widgets/transaction_history.dart';

const _paymentsGreen = Color(0xFF078C62);
const _paymentsDeepGreen = Color(0xFF005943);
const _paymentsPage = Color(0xFFF8FAFB);

/// Remittances, hosted OPay payments and the driver's complete transaction log.
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final TextEditingController _referenceController = TextEditingController();
  late final ShellController _shell;
  Timer? _searchTimer;
  DateTimeRange? _dateRange;
  Map<String, dynamic> _dashboard = {};
  bool _summaryLoading = true;
  String? _summaryError;
  List<Map<String, dynamic>> _items = [];
  Map<String, dynamic> _pagination = {};
  String _statusFilter = 'all';
  String? _loadError;
  String? _verifyingOpayReference;
  int _requestSerial = 0;
  int _activeSegment = 0;
  String _activeRemittanceFilter = 'due';
  bool _loading = true;
  bool _loadingMore = false;
  bool _startingPayment = false;

  @override
  void initState() {
    super.initState();
    _shell = context.read<ShellController>();
    _activeSegment = _shell.paymentsSegment;
    _activeRemittanceFilter = _shell.remittanceFilter;
    _shell.addListener(_onShellChanged);
    _loadDashboard();
    _loadSection();
  }

  @override
  void dispose() {
    _shell.removeListener(_onShellChanged);
    _searchTimer?.cancel();
    _referenceController.dispose();
    super.dispose();
  }

  void _onShellChanged() {
    if (!mounted) return;
    final segmentChanged = _activeSegment != _shell.paymentsSegment;
    final remittanceChanged =
        _activeRemittanceFilter != _shell.remittanceFilter;
    if (!segmentChanged && !remittanceChanged) return;

    setState(() {
      _activeSegment = _shell.paymentsSegment;
      _activeRemittanceFilter = _shell.remittanceFilter;
      if (segmentChanged) _statusFilter = 'all';
    });
    _loadSection();
  }

  Future<void> _loadDashboard() async {
    if (!mounted) return;
    setState(() {
      _summaryLoading = _dashboard.isEmpty;
      _summaryError = null;
    });
    try {
      final response = await ApiClient.instance.get('driver/dashboard');
      if (!mounted) return;
      setState(() => _dashboard = asMap(response['data']));
    } on ApiException {
      if (mounted) {
        setState(() => _summaryError =
            'Could not load your payment totals. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _summaryLoading = false);
    }
  }

  Future<void> _refresh() async {
    await Future.wait([_loadDashboard(), _loadSection()]);
  }

  Future<void> _loadSection({bool append = false}) async {
    if (append && (_loadingMore || !_hasMore)) return;
    final serial = ++_requestSerial;
    final page = append ? _currentPage + 1 : 1;
    final segment = _shell.paymentsSegment;
    final status = segment == 0 ? _shell.remittanceFilter : _statusFilter;
    final params = <String, String>{
      'page': '$page',
      if (segment == 1) 'limit': '20',
      if (segment != 1) 'per_page': '20',
      'status': status,
      if (_referenceController.text.trim().isNotEmpty)
        'reference': _referenceController.text.trim(),
      if (_dateRange != null) ...{
        'from': DateFormat('yyyy-MM-dd').format(_dateRange!.start),
        'to': DateFormat('yyyy-MM-dd').format(_dateRange!.end),
      },
    };
    final endpoint = switch (segment) {
      0 || 2 => 'driver/remittance/all',
      _ => 'driver/payments/opay',
    };

    setState(() {
      if (append) {
        _loadingMore = true;
      } else {
        _loading = true;
        _items = [];
        _loadError = null;
        _pagination = {};
      }
    });

    try {
      final response = await ApiClient.instance.get(
        '$endpoint?${Uri(queryParameters: params).query}',
      );
      final rawData = asList(response['data']);
      final loaded = rawData.map((item) => asMap(item)).toList();
      final pagination = asMap(response['pagination']);
      if (!mounted || serial != _requestSerial) return;

      setState(() {
        _items = append ? [..._items, ...loaded] : loaded;
        _pagination = pagination.isNotEmpty
            ? pagination
            : {
                'current_page': page,
                'last_page': loaded.length >= 20 ? page + 1 : page,
                'total': loaded.length,
              };
        _loadError = null;
      });
    } on ApiException {
      if (mounted && serial == _requestSerial) {
        setState(() =>
            _loadError = 'Could not load your payments. Please try again.');
      }
    } finally {
      if (mounted && serial == _requestSerial) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  int get _currentPage =>
      int.tryParse('${_pagination['current_page'] ?? 1}') ?? 1;

  int get _lastPage => int.tryParse('${_pagination['last_page'] ?? 1}') ?? 1;

  bool get _hasMore => _currentPage < _lastPage;

  void _searchChanged(String _) {
    _searchTimer?.cancel();
    _searchTimer =
        Timer(const Duration(milliseconds: 450), () => _loadSection());
  }

  Future<void> _chooseDateRange() async {
    final now = DateTime.now();
    final selected = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year, now.month, now.day),
      initialDateRange: _dateRange,
      helpText: 'Filter payment dates',
      saveText: 'Apply dates',
    );
    if (!mounted) return;
    if (selected != null) {
      setState(() => _dateRange = selected);
      _loadSection();
    }
  }

  void _selectStatus(String status) {
    if (_activeSegment == 0) {
      _shell.setRemittanceFilter(status);
      return;
    }
    if (_statusFilter == status) return;
    setState(() => _statusFilter = status);
    _loadSection();
  }

  List<(String, String)> get _filters => switch (_shell.paymentsSegment) {
        0 => const [
            ('due', 'Due'),
            ('awaiting', 'Sent for review'),
            ('paid', 'Paid'),
            ('rejected', 'Not approved'),
          ],
        1 => const [
            ('all', 'All'),
            ('pending', 'Waiting'),
            ('successful', 'Paid'),
            ('failed', 'Failed'),
            ('closed', 'Cancelled'),
          ],
        _ => const [
            ('all', 'All'),
            ('due', 'Due'),
            ('awaiting', 'Sent for review'),
            ('paid', 'Paid'),
            ('rejected', 'Not approved'),
          ],
      };

  String get _selectedFilter =>
      _shell.paymentsSegment == 0 ? _shell.remittanceFilter : _statusFilter;

  @override
  Widget build(BuildContext context) {
    final segment = context.watch<ShellController>().paymentsSegment;
    final summary = asMap(_dashboard['remittance_summary']);
    final pendingCount = int.tryParse('${summary['pending_count'] ?? 0}') ?? 0;
    final paidCount = int.tryParse('${summary['paid_count'] ?? 0}') ?? 0;
    final totalPaid = asDouble(summary['total_paid']);
    final outstanding = asDouble(summary['pending_amount']);
    final total = int.tryParse('${_pagination['total'] ?? _items.length}') ??
        _items.length;
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final activityTitle = switch (segment) {
      0 => 'Daily payment history',
      1 => 'OPay payments',
      _ => 'All payments',
    };

    return Scaffold(
      backgroundColor: _paymentsPage,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.centerLeft,
            colors: [Color(0xFFE8F8F0), _paymentsPage, _paymentsPage],
            stops: [0, .28, 1],
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: RefreshIndicator(
            color: _paymentsGreen,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                wide ? 32 : 17,
                wide ? 26 : 14,
                wide ? 32 : 17,
                wide ? 48 : 108,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Payments',
                                style: TextStyle(
                                  color: AppColors.navyDark,
                                  fontSize: 20,
                                  height: 1.1,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.45,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Your daily and OPay payments',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: _refresh,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.stroke),
                              ),
                              child: const Icon(
                                Icons.refresh_rounded,
                                color: _paymentsDeepGreen,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      if (_dashboard.isEmpty && _summaryLoading)
                        const SkeletonBlock(height: 132)
                      else if (_dashboard.isEmpty && _summaryError != null)
                        ErrorCard(
                            message: _summaryError!, onRetry: _loadDashboard)
                      else
                        PaymentsHeader(
                          outstanding: outstanding,
                          pendingCount: pendingCount,
                          paidCount: paidCount,
                          totalPaid: totalPaid,
                        ),
                      const SizedBox(height: 12),
                      PaymentSegments(
                        selected: segment,
                        pendingCount: pendingCount,
                        opayCount: segment == 1 ? total : 0,
                        onChanged: _shell.setPaymentsSegment,
                      ),
                      const SizedBox(height: 10),
                      _buildFilters(),
                      const SizedBox(height: 9),
                      _buildSearchAndDate(),
                      const SizedBox(height: 14),
                      Row(children: [
                        Container(
                          width: 4,
                          height: 17,
                          decoration: BoxDecoration(
                            color: const Color(0xFF13A85A),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            activityTitle,
                            style: const TextStyle(
                              color: AppColors.navyDark,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -.2,
                            ),
                          ),
                        ),
                        if (!_loading || _items.isNotEmpty)
                          Text(
                            '$total ${total == 1 ? 'payment' : 'payments'}',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ]),
                      const SizedBox(height: 8),
                      if (_loading && _items.isNotEmpty) ...[
                        const LinearProgressIndicator(
                          minHeight: 2,
                          color: _paymentsGreen,
                        ),
                        const SizedBox(height: 10),
                      ],
                      if (_loading && _items.isEmpty)
                        const _PaymentsLoadingCard()
                      else if (_loadError != null && _items.isEmpty)
                        ErrorCard(
                            message: _loadError!, onRetry: () => _loadSection())
                      else ...[
                        if (_loadError != null) ...[
                          _InlineLoadError(
                            message: _loadError!,
                            onRetry: () => _loadSection(),
                          ),
                          const SizedBox(height: 10),
                        ],
                        _buildList(),
                        if (_items.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _PaginationFooter(
                            shown: _items.length,
                            total: total,
                            hasMore: _hasMore,
                            loading: _loadingMore,
                            onLoadMore: () => _loadSection(append: true),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (value, label) in _filters) ...[
              Padding(
                padding: const EdgeInsets.only(right: 7),
                child: Material(
                  color: _selectedFilter == value
                      ? const Color(0xFFE2F6EC)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  child: InkWell(
                    onTap: () => _selectStatus(value),
                    borderRadius: BorderRadius.circular(30),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: _selectedFilter == value
                              ? const Color(0xFFB9E9D0)
                              : AppColors.stroke,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          color: _selectedFilter == value
                              ? _paymentsDeepGreen
                              : AppColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );

  Widget _buildSearchAndDate() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Container(
                height: 46,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: AppColors.stroke),
                ),
                child: TextField(
                  controller: _referenceController,
                  onChanged: _searchChanged,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(color: AppColors.ink, fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Search payment number',
                    filled: false,
                    fillColor: Colors.transparent,
                    hintStyle: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded,
                        color: _paymentsDeepGreen, size: 20),
                    suffixIcon: _referenceController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            onPressed: () {
                              _referenceController.clear();
                              _loadSection();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 46,
              height: 46,
              child: Material(
                color:
                    _dateRange == null ? Colors.white : const Color(0xFFE2F6EC),
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  onTap: _chooseDateRange,
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppColors.stroke),
                    ),
                    child: Icon(
                      Icons.calendar_month_rounded,
                      color: _dateRange == null
                          ? _paymentsDeepGreen
                          : _paymentsGreen,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          ]),
          if (_dateRange != null) ...[
            const SizedBox(height: 7),
            InputChip(
              avatar: const Icon(Icons.event_available_rounded, size: 16),
              label: Text(
                '${DateFormat('d MMM yyyy').format(_dateRange!.start)} – ${DateFormat('d MMM yyyy').format(_dateRange!.end)}',
              ),
              onDeleted: () {
                setState(() => _dateRange = null);
                _loadSection();
              },
              deleteIconColor: AppColors.muted,
              labelStyle: const TextStyle(
                color: AppColors.navy,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              backgroundColor: AppColors.mint,
            ),
          ],
        ],
      );

  Widget _buildList() {
    if (_items.isEmpty && !_loading) {
      final (icon, title, message) = switch (_shell.paymentsSegment) {
        0 => (
            Icons.receipt_long_outlined,
            'No payments found',
            'Try another date or payment choice.',
          ),
        1 => (
            Icons.sync_alt_rounded,
            'No OPay payments yet',
            'Your OPay payment history will appear here.',
          ),
        _ => (
            Icons.receipt_long_outlined,
            'No payments found',
            'Your daily payment history will appear here.',
          ),
      };
      return CardSurface(
        child: EmptyState(icon: icon, title: title, message: message),
      );
    }

    return switch (_shell.paymentsSegment) {
      0 => RemittanceList(
          items: _items,
          emptyTitle: 'No daily payments',
          emptyMessage: 'Payments matching these choices will appear here.',
          onPay: _startingPayment
              ? null
              : (item) => _payRemittance(
                    item,
                    maximum: asDouble(
                        asMap(_dashboard['hire_purchase'])['total_balance']),
                  ),
        ),
      1 => OpayPaymentHistory(
          items: _items,
          verifyingReference: _verifyingOpayReference,
          onVerify: _verifyOpayPayment,
        ),
      _ => TransactionHistory(items: _items),
    };
  }

  Future<void> _payRemittance(
    Map<String, dynamic> item, {
    double maximum = 0,
  }) async {
    if (_startingPayment) return;
    final minimum = asDouble(item['minimum_amount'] ?? item['amount']);
    final amount = await showPaymentAmountSheet(
      context,
      title: 'Pay daily payment',
      minimum: minimum,
      maximum: maximum > 0 ? maximum : null,
      description: 'This is the minimum amount. You can choose to pay more.',
    );
    if (amount != null) {
      await _createCheckout(
        purpose: 'remittance',
        amount: amount,
        transactionId: item['id'],
      );
    }
  }

  Future<void> _createCheckout({
    required String purpose,
    required double amount,
    dynamic transactionId,
  }) async {
    if (_startingPayment) return;
    setState(() => _startingPayment = true);
    try {
      Map<String, dynamic>? response;
      while (mounted && response == null) {
        if (!mounted) return;
        unawaited(showDialog<void>(
          context: context,
          useRootNavigator: true,
          barrierDismissible: false,
          builder: (_) => const _CheckoutPreparingDialog(),
        ));
        // Let the modal paint before beginning the request that creates the
        // hosted session, so even a quick response gives immediate feedback.
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (!mounted) return;

        try {
          response = await ApiClient.instance.post(
            'driver/payments/opay/checkout',
            {
              'purpose': purpose,
              'amount': amount,
              if (transactionId != null) 'transaction_id': transactionId,
            },
          );
        } on ApiException catch (exception) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          final retry = await _askRetry(
            'We could not start this payment. Please check your connection and try again.',
            allowRetry: exception.statusCode != 422,
          );
          if (!retry) return;
        } catch (exception) {
          if (mounted) Navigator.of(context, rootNavigator: true).pop();
          final retry = await _askRetry(
            'We could not start this payment. Please try again.',
          );
          if (!retry) return;
        }

        if (response == null) continue;
        if (mounted) Navigator.of(context, rootNavigator: true).pop();

        final data = asMap(response['data']);
        final checkoutUrl = data['checkout_url']?.toString() ?? '';
        final reference = data['reference']?.toString() ?? '';
        if (checkoutUrl.isEmpty || reference.isEmpty) {
          response = null;
          final retry = await _askRetry(
              'We could not open the payment page. Please try again.');
          if (!retry) return;
          continue;
        }

        if (!mounted) return;
        final result = await Navigator.of(context).push<OpayCheckoutResult>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => OpayCheckoutPage(
              checkoutUrl: checkoutUrl,
              reference: reference,
              amount: asDouble(data['amount']) > 0
                  ? asDouble(data['amount'])
                  : amount,
              environment: data['environment']?.toString() ?? 'live',
            ),
          ),
        );

        if (!mounted) return;
        if (result != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: result.paid ? AppColors.success : null,
            ),
          );
        }
        await _refresh();
      }
    } finally {
      if (mounted) setState(() => _startingPayment = false);
    }
  }

  Future<bool> _askRetry(String message, {bool allowRetry = true}) async {
    if (!mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            icon: const Icon(Icons.wifi_off_rounded),
            title: const Text('Payment could not start'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Close'),
              ),
              if (allowRetry)
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Try again'),
                ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _verifyOpayPayment(Map<String, dynamic> item) async {
    final reference = item['reference']?.toString() ?? '';
    if (reference.isEmpty || _verifyingOpayReference != null) return;
    setState(() => _verifyingOpayReference = reference);
    try {
      await ApiClient.instance.post(
        'driver/payments/opay/${Uri.encodeComponent(reference)}/verify',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment information updated.'),
          ),
        );
      }
      await _loadSection();
      await _loadDashboard();
    } on ApiException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Could not check this payment. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _verifyingOpayReference = null);
    }
  }
}

class _CheckoutPreparingDialog extends StatelessWidget {
  const _CheckoutPreparingDialog();

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(26),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: AppColors.teal,
              ),
            ),
            const SizedBox(width: 18),
            const Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Getting your payment ready',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Connecting to OPay…',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ],
              ),
            ),
          ]),
        ),
      );
}

class _PaymentsLoadingCard extends StatelessWidget {
  const _PaymentsLoadingCard();

  @override
  Widget build(BuildContext context) => const CardSurface(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        child: Row(children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: _paymentsGreen,
            ),
          ),
          SizedBox(width: 11),
          Text(
            'Loading payments…',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ]),
      );
}

class _InlineLoadError extends StatelessWidget {
  const _InlineLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => CardSurface(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(children: [
          const Icon(Icons.cloud_off_rounded,
              color: AppColors.warning, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.ink, fontSize: 12),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ]),
      );
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.shown,
    required this.total,
    required this.hasMore,
    required this.loading,
    required this.onLoadMore,
  });

  final int shown;
  final int total;
  final bool hasMore;
  final bool loading;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(
          'Showing $shown of $total payments',
          style: const TextStyle(color: AppColors.muted, fontSize: 10),
        ),
        if (hasMore) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: loading ? null : onLoadMore,
            style: OutlinedButton.styleFrom(
              foregroundColor: _paymentsDeepGreen,
              side: const BorderSide(color: Color(0xFFB9E9D0)),
              minimumSize: const Size(0, 38),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.expand_more_rounded),
            label: Text(loading ? 'Loading…' : 'Show more payments'),
          ),
        ],
      ]);
}
