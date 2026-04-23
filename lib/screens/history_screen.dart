// lib/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart'; 
import '../providers/attendance_provider.dart';
import '../widgets/history_card.dart';
import '../widgets/custom_segment.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

// ... (Keep your imports and class declaration the same)

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'All'; 
  final ScrollController _scrollController = ScrollController();
  
  // ADD THIS: A local loading state to show the bottom spinner
  bool _isLoadingMore = false; 

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll); // Extracted to a clean method
  }

  @override
  void dispose() {
    _scrollController.dispose(); // CRITICAL: Always dispose controllers to prevent memory leaks!
    super.dispose();
  }

  // --- INFINITE SCROLL LOGIC ---

  Future<void> _onScroll() async {
    final provider = Provider.of<AttendanceProvider>(context, listen: false);

    // CRITICAL FIX: Added `maxScrollExtent > 0` so it doesn't auto-trigger on short lists!
    if (_scrollController.position.maxScrollExtent > 0 && 
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50 && 
        !_isLoadingMore) {
      
      setState(() => _isLoadingMore = true);
      
      await provider.fetchMoreData(); 

      if (mounted) {
        setState(() => _isLoadingMore = false);
      }
    }
  }

  String _getMonthHeader(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MMMM yyyy').format(date);
    } catch (e) {
      return "Archive"; 
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AttendanceProvider>(context);
    String dataFilter = _selectedFilter == 'Leaves' ? 'Leave' : _selectedFilter;

    final filteredList = _selectedFilter == 'All'
        ? provider.history
        : provider.history.where((item) => item.type == dataFilter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Activity History", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      body: Column(
        children: [
          CustomSegment(
            options: const ['All', 'Attendance', 'Leaves'],
            currentValue: _selectedFilter,
            onValueChanged: (newValue) => setState(() => _selectedFilter = newValue),
          ),

          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Provider.of<AttendanceProvider>(context, listen: false).refreshData();
              },
              child: filteredList.isEmpty
                  ? LayoutBuilder(
                      builder: (context, constraints) => ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          Container(
                            height: constraints.maxHeight,
                            alignment: Alignment.center,
                            child: const Text("No records found", style: TextStyle(color: AppColors.textSub)),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      // CRITICAL FIX: Attach the controller here so it actually listens to the scroll!
                      controller: _scrollController, 
                      
                      physics: const AlwaysScrollableScrollPhysics(), 
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      
                      // ADD 1 to the length if we are loading more, so we have space for the spinner
                      itemCount: filteredList.length + (_isLoadingMore ? 1 : 0),
                      
                      itemBuilder: (context, index) {
                        // If we are at the very end of the list and _isLoadingMore is true, show the spinner
                        if (index == filteredList.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child: Center(
                              child: CircularProgressIndicator(color: AppColors.primary),
                            ),
                          );
                        }

                        final item = filteredList[index];
                        final bool isFirstOfMonth = index == 0 || 
                            _getMonthHeader(item.date) != _getMonthHeader(filteredList[index - 1].date);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isFirstOfMonth) ...[
                              Padding(
                                padding: const EdgeInsets.only(top: 25, bottom: 10, left: 5),
                                child: Text(
                                  _getMonthHeader(item.date).toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11, 
                                    fontWeight: FontWeight.w800, 
                                    color: AppColors.textSub,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                            ],
                            
                            HistoryCard(item: item),

                            if (index == filteredList.length - 1 && !_isLoadingMore) 
                              const SizedBox(height: 30),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
