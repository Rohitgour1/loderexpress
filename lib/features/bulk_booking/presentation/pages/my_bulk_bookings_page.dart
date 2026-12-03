import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../common/app_arguments.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/bulk_booking_models.dart';
import '../../data/repository/bulk_booking_api.dart';
import '../widgets/bulk_status_badge.dart';
import 'bulk_booking_detail_page.dart';
import 'bulk_booking_form_page.dart';

class MyBulkBookingsPage extends StatefulWidget {
  static const String routeName = '/myBulkBookings';
  final MyBulkBookingsArguments? arg;

  const MyBulkBookingsPage({super.key, this.arg});

  @override
  State<MyBulkBookingsPage> createState() => _MyBulkBookingsPageState();
}

class _MyBulkBookingsPageState extends State<MyBulkBookingsPage> {
  final BulkBookingApi _bulkApi = BulkBookingApi();
  final ScrollController _scrollController = ScrollController();

  List<BulkBookingItem> _bookings = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String _errorMessage = '';
  int _currentPage = 1;
  int _lastPage = 1;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadBookings(page: 1);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 150 &&
        !_isLoadingMore &&
        _currentPage < _lastPage) {
      _loadMore();
    }
  }

  Future<void> _loadBookings({int page = 1}) async {
    setState(() {
      _isLoading = page == 1;
      _errorMessage = '';
    });
    try {
      final response = await _bulkApi.getBulkBookingsApi(page: page);
      if (response.statusCode == 200) {
        final resModel = BulkBookingListResponse.fromJson(response.data);
        setState(() {
          _currentPage = resModel.currentPage;
          _lastPage = resModel.lastPage;
          if (page == 1) {
            _bookings = resModel.data;
          } else {
            _bookings.addAll(resModel.data);
          }
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = response.data?['message'] ??
              (mounted
                  ? AppLocalizations.of(context)!.failedToLoadBulkBookings
                  : 'Failed to load bulk bookings');
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading bulk bookings: $e');
      setState(() {
        _errorMessage = mounted
            ? AppLocalizations.of(context)!.errorFetchingBulkBookings
            : 'An error occurred while fetching bulk bookings';
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _currentPage >= _lastPage) return;
    setState(() => _isLoadingMore = true);
    try {
      final nextPage = _currentPage + 1;
      final response = await _bulkApi.getBulkBookingsApi(page: nextPage);
      if (response.statusCode == 200) {
        final resModel = BulkBookingListResponse.fromJson(response.data);
        setState(() {
          _currentPage = resModel.currentPage;
          _lastPage = resModel.lastPage;
          _bookings.addAll(resModel.data);
        });
      }
    } catch (e) {
      debugPrint('Load more error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  List<BulkBookingItem> get _filteredBookings {
    if (_selectedFilter == 'all') return _bookings;
    return _bookings
        .where((b) => b.status.toLowerCase() == _selectedFilter)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.myBulkBookings,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          AppLocalizations.of(context)!.bookNewFleet,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          Navigator.pushNamed(
            context,
            BulkBookingFormPage.routeName,
            arguments: BulkBookingFormArguments(userData: widget.arg?.userData),
          ).then((_) => _loadBookings(page: 1));
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Chips
            _buildFilterChips(),
        
            // Content List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage.isNotEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error_outline,
                                  size: 45, color: Colors.red),
                              const SizedBox(height: 12),
                              Text(_errorMessage,
                                  style: GoogleFonts.inter(fontSize: 14)),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => _loadBookings(page: 1),
                                child: Text(AppLocalizations.of(context)!.retryLoadingVehicles),
                              ),
                            ],
                          ),
                        )
                      : _filteredBookings.isEmpty
                          ? _buildEmptyState()
                          : RefreshIndicator(
                              onRefresh: () => _loadBookings(page: 1),
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                                itemCount: _filteredBookings.length +
                                    (_isLoadingMore ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == _filteredBookings.length) {
                                    return const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(16),
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                  final item = _filteredBookings[index];
                                  return _buildBookingCard(item, isDark);
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      {'key': 'all', 'label': AppLocalizations.of(context)!.filterAll},
      {'key': 'pending', 'label': AppLocalizations.of(context)!.statusPending},
      {'key': 'in_progress', 'label': AppLocalizations.of(context)!.statusInProgress},
      {'key': 'confirmed', 'label': AppLocalizations.of(context)!.statusConfirmed},
      {'key': 'completed', 'label': AppLocalizations.of(context)!.statusCompleted},
      {'key': 'cancelled', 'label': AppLocalizations.of(context)!.statusCancelled},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              label: Text(f['label']!),
              selected: isSelected,
              selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
              checkmarkColor: Theme.of(context).primaryColor,
              labelStyle: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? Theme.of(context).primaryColor
                    : Theme.of(context).primaryColorDark,
              ),
              onSelected: (selected) {
                if (selected) {
                  setState(() => _selectedFilter = f['key']!);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBookingCard(BulkBookingItem item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withOpacity(0.6),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(
              context,
              BulkBookingDetailPage.routeName,
              arguments: BulkBookingDetailArguments(
                id: item.id,
                userData: widget.arg?.userData,
              ),
            ).then((_) => _loadBookings(page: 1));
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Number & Status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.local_shipping_rounded,
                            size: 18,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '#${item.bookingNumber}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColorDark,
                          ),
                        ),
                      ],
                    ),
                    BulkStatusBadge(
                      status: item.status,
                      customLabel: item.statusLabel,
                    ),
                  ],
                ),

                const Divider(height: 20),

                // Vehicle & Fleet size
                Row(
                  children: [
                    Text(
                      item.vehicleTypeName.isNotEmpty
                          ? item.vehicleTypeName
                          : 'Commercial Fleet',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).primaryColorDark,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${item.noOfVehicles} ${AppLocalizations.of(context)!.vehicles}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Driver allocation badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[850] : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person_pin,
                              size: 16, color: Colors.blue),
                          const SizedBox(width: 6),
                          Text(
                            '${AppLocalizations.of(context)!.driversAssigned}: ${item.driversAssigned}/${item.noOfVehicles}',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${item.tripsCreated} ${AppLocalizations.of(context)!.tripsCreated}',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: Theme.of(context).hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Pickup location
                if (item.pickAddress.isNotEmpty)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on,
                          size: 16, color: Colors.green),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          item.pickAddress,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 10),

                // Bottom row: Date & View Details
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.createdAt,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: Theme.of(context).hintColor,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.viewDetail,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 12,
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.local_shipping_outlined,
                size: 44,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context)!.noBulkBookingsYet,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColorDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.noBulkBookingsYetDesc,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.add),
              label: Text(AppLocalizations.of(context)!.bookNewFleet),
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  BulkBookingFormPage.routeName,
                  arguments:
                      BulkBookingFormArguments(userData: widget.arg?.userData),
                ).then((_) => _loadBookings(page: 1));
              },
            ),
          ],
        ),
      ),
    );
  }
}
