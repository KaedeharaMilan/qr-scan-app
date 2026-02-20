import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ticket.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'scanner_screen.dart';
import 'add_ticket_screen.dart';
import 'profile_screen.dart';

enum TicketFilter { all, redeemed, unredeemed }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ApiService _api = ApiService();
  List<Ticket> _tickets = [];
  bool _isLoading = true;
  TicketFilter _filter = TicketFilter.all;

  @override
  void initState() {
    super.initState();
    _refreshTickets();
  }

  Future<void> _refreshTickets() async {
    setState(() => _isLoading = true);
    try {
      final data = await _api.getTickets();
      setState(() => _tickets = data);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load tickets'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteTicket(String id) async {
    final ok = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text('Delete Ticket'),
            content:
                Text('Are you sure you want to delete this ticket? This action cannot be undone.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  'Delete',
                  style: TextStyle(color: AppColors.danger),
                ),
              ),
            ],
          ),
        ) ??
        false;
    if (!ok) return;

    try {
      await _api.deleteTicket(id);
      await _refreshTickets();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ticket deleted'),
          backgroundColor: AppColors.secondary,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Delete failed'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  List<Ticket> get _filteredTickets {
    switch (_filter) {
      case TicketFilter.redeemed:
        return _tickets
            .where((t) => t.status.toLowerCase() == 'redeemed')
            .toList();
      case TicketFilter.unredeemed:
        return _tickets
            .where((t) => t.status.toLowerCase() != 'redeemed')
            .toList();
      case TicketFilter.all:
        return _tickets;
    }
  }

  Color _statusColor(String status) =>
      status.toLowerCase() == 'redeemed' ? AppColors.secondary : AppColors.warning;

  IconData _statusIcon(String status) =>
      status.toLowerCase() == 'redeemed' ? Icons.check_circle : Icons.schedule;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Tickets'),
        actions: [
          Tooltip(
            message: 'Scan QR',
            child: IconButton(
              icon: Icon(Icons.qr_code_scanner),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ScannerScreen()),
              ).then((r) {
                if (r == true) _refreshTickets();
              }),
            ),
          ),
          Tooltip(
            message: 'Profile',
            child: IconButton(
              icon: Icon(Icons.person),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      'All',
                      _filter == TicketFilter.all,
                      () => setState(() => _filter = TicketFilter.all),
                    ),
                    SizedBox(width: 8),
                    _buildFilterChip(
                      'Redeemed',
                      _filter == TicketFilter.redeemed,
                      () => setState(() => _filter = TicketFilter.redeemed),
                    ),
                    SizedBox(width: 8),
                    _buildFilterChip(
                      'Unredeemed',
                      _filter == TicketFilter.unredeemed,
                      () => setState(() => _filter = TicketFilter.unredeemed),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: _refreshTickets,
                      color: AppColors.primary,
                      child: _filteredTickets.isEmpty
                          ? ListView(
                              physics: AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(height: 80),
                                Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.inbox_outlined,
                                        size: 64,
                                        color: AppColors.textMuted,
                                      ),
                                      SizedBox(height: 16),
                                      Text(
                                        'No tickets found',
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              itemCount: _filteredTickets.length,
                              itemBuilder: (context, index) {
                                final t = _filteredTickets[index];
                                return Padding(
                                  padding:
                                      EdgeInsets.symmetric(vertical: 8),
                                  child: Card(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(16),
                                        border: Border.all(
                                          color: _statusColor(t.status)
                                              .withOpacity(0.3),
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(16),
                                        child: Material(
                                          child: InkWell(
                                            onTap: () {},
                                            child: Padding(
                                              padding: EdgeInsets.all(16),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              t.name,
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .titleLarge,
                                                              maxLines: 2,
                                                              overflow:
                                                                  TextOverflow
                                                                      .ellipsis,
                                                            ),
                                                            SizedBox(height: 6),
                                                            Text(
                                                              DateFormat
                                                                      .yMMMd()
                                                                  .add_jm()
                                                                  .format(
                                                                      t.createdAt),
                                                              style: Theme.of(
                                                                      context)
                                                                  .textTheme
                                                                  .labelSmall,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      SizedBox(width: 16),
                                                      Container(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                          horizontal: 12,
                                                          vertical: 8,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: _statusColor(
                                                                  t.status)
                                                              .withOpacity(
                                                                  0.15),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(8),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize
                                                                  .min,
                                                          children: [
                                                            Icon(
                                                              _statusIcon(
                                                                  t.status),
                                                              color:
                                                                  _statusColor(
                                                                      t.status),
                                                              size: 18,
                                                            ),
                                                            SizedBox(width: 6),
                                                            Text(
                                                              t.status,
                                                              style: TextStyle(
                                                                color:
                                                                    _statusColor(
                                                                        t.status),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w600,
                                                                fontSize: 12,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(height: 12),
                                                  Align(
                                                    alignment: Alignment
                                                        .centerRight,
                                                    child: IconButton(
                                                      icon: Icon(
                                                        Icons
                                                            .delete_outline,
                                                        color: AppColors
                                                            .danger,
                                                      ),
                                                      onPressed: () =>
                                                          _deleteTicket(
                                                              t.id),
                                                      tooltip: 'Delete',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FloatingActionButton.extended(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTicketScreen()),
          ).then((r) {
            if (r == true) _refreshTickets();
          }),
          label: Text('Add Ticket'),
          icon: Icon(Icons.add),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected, VoidCallback onTap) {
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: selected ? Colors.white : AppColors.textDark,
        ),
      ),
      selected: selected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.transparent,
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      selectedColor: AppColors.primary,
    );
  }
}
