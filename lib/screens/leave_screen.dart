import 'package:attendease_pro/models/leave_balance.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Imports
import '../theme/app_colors.dart';
import '../providers/attendance_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/input_field.dart';
import '../widgets/custom_chip_selector.dart'; 
import '../widgets/date_selector.dart';       

class LeaveScreen extends StatefulWidget {
  const LeaveScreen({super.key});

  @override
  State<LeaveScreen> createState() => _LeaveScreenState();
}

class _LeaveScreenState extends State<LeaveScreen> {
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // --- STATE ---
  String _selectedType = 'Annual';
  String _duration = 'Full Day'; 
  DateTime _fromDate = DateTime.now();
  DateTime _toDate = DateTime.now();
  final _reasonController = TextEditingController();
  String _totalDays = "1 Day(s)"; // 1. Standardized initial text

  // --- CONFIG ---
  final Map<String, dynamic> _leaveTypes = {
    'Annual': {'icon': Icons.beach_access, 'color': AppColors.primary, 'balance': 12},
    'Sick':   {'icon': Icons.medical_services, 'color': AppColors.danger, 'balance': 6},
    'Casual': {'icon': Icons.fiber_manual_record, 'color': AppColors.warning, 'balance': 3},
    'Special':{'icon': Icons.star, 'color': const Color(0xFF8B5CF6), 'balance': 5},
  };

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  // --- LOGIC: Day Calculation ---
  void _calculateDays() {
    // Half Day Logic
    if (_duration == 'Morning' || _duration == 'Afternoon') {
      // CRITICAL FIX: Silently sync the hidden To-Date so it doesn't get left behind!
      _toDate = _fromDate;
      setState(() => _totalDays = "0.5 Days");
      return;
    }
    
    // Full Day Logic
    final d1 = DateTime(_fromDate.year, _fromDate.month, _fromDate.day);
    final d2 = DateTime(_toDate.year, _toDate.month, _toDate.day);
    final difference = d2.difference(d1).inDays;

    if (difference < 0) {
      setState(() => _totalDays = "Invalid Dates");
    } else {
      setState(() => _totalDays = "${difference + 1} Day(s)");
    }
  }

  // --- LOGIC: Date Selection ---
  Future<void> _selectDate(BuildContext context, bool isFrom) async {
    final DateTime initial = isFrom ? _fromDate : _toDate;
    
    // 2. TIME TRAVEL FIX: Prevent selecting a "To Date" that is earlier than the "From Date"
    final DateTime firstAllowedDate = isFrom ? DateTime(2020) : _fromDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstAllowedDate, // Applies the fix here!
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: _leaveTypes[_selectedType]['color']),
          ),
          child: Transform.scale(
            scale: 0.8, 
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
          // Auto-adjust the To-Date if they pushed the From-Date past it
          if (_toDate.isBefore(_fromDate)) _toDate = _fromDate;
        } else {
          _toDate = picked;
        }
        _calculateDays();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // CRITICAL FIX: Ask the backend for fresh balances every time this screen opens!
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AttendanceProvider>().refreshData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AttendanceProvider>(context); 
    
    final currentTheme = _leaveTypes[_selectedType];
    final Color themeColor = currentTheme['color'];
    
    final balanceItem = provider.leaveBalances.firstWhere(
      (b) => b.type == _selectedType,
      orElse: () => LeaveBalance(type: _selectedType, available: 0.0, total: 0.0),
    );

    final double balance = balanceItem.available;
    
    String formatBalance(double val) {
      return val % 1 == 0 ? val.toInt().toString() : val.toString();
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Request Leave", style: TextStyle(color: AppColors.textMain, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false, 
      ),
      // 3. KEYBOARD TRAP FIX: Added GestureDetector
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. DYNAMIC HEADER CARD
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [themeColor, themeColor.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: themeColor.withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 8))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Available Balance", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 5),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              "${formatBalance(balance)} Days",
                              key: ValueKey<double>(balance),
                              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)
                            ),
                          ),
                          Text("$_selectedType Leave Available", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      Icon(currentTheme['icon'], color: Colors.white.withValues(alpha: 0.2), size: 60),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. LEAVE TYPE GRID
                const Text("Select Leave Type", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textMain)),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1, 
                  children: _leaveTypes.keys.map((type) {
                    final bool isSelected = _selectedType == type;
                    final itemColor = _leaveTypes[type]['color'];
                    
                    return GestureDetector(
                      onTap: () => setState(() => _selectedType = type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected ? itemColor.withOpacity(0.1) : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: isSelected ? itemColor : Colors.transparent, width: 2),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_leaveTypes[type]['icon'], color: isSelected ? itemColor : AppColors.textSub, size: 24),
                            const SizedBox(height: 8),
                            Text(type, style: TextStyle(fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? itemColor : AppColors.textSub)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // 3. DURATION
                const Text("Duration", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textMain)),
                const SizedBox(height: 12),
                CustomChipSelector(
                  options: const ['Full Day', 'Morning', 'Afternoon'],
                  selectedValue: _duration,
                  onSelected: (val) {
                    setState(() {
                      _duration = val;
                      _calculateDays();
                    });
                  },
                ),
                const SizedBox(height: 20),

                // 4. DATE SELECTORS
                Row(
                  children: [
                    Expanded(
                      child: DateSelector(
                        label: "From Date",
                        date: _fromDate,
                        onTap: () => _selectDate(context, true),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    if (_duration == 'Full Day') 
                      Expanded(
                        child: DateSelector(
                          label: "To Date",
                          date: _toDate,
                          onTap: () => _selectDate(context, false),
                        ),
                      )
                    else 
                      const Spacer(), 
                  ],
                ),
                
                Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 20),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Text(
                        "Total: $_totalDays", 
                        key: ValueKey<String>(_totalDays),
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          // Change color to red if dates are invalid
                          color: _totalDays == "Invalid Dates" ? AppColors.danger : themeColor
                        )
                      ),
                    ),
                  ),
                ),

                // 5. REASON INPUT
                InputField(
                  label: "Reason",
                  controller: _reasonController,
                  maxLines: 3,
                  validator: (val) => val!.isEmpty ? "Please enter a reason" : null,
                ),
                const SizedBox(height: 30),

                // 6. SUBMIT BUTTON
                CustomButton(
                  text: "Submit Request",
                  isLoading: provider.isLoading,
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return; // 1. Guard against empty reason

                    // 2. NEW Guard against impossible math!
                    if (_totalDays == "Invalid Dates") {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Please select valid dates."),
                          backgroundColor: AppColors.danger,
                        )
                      );
                      return;
                    }
                    
                    FocusManager.instance.primaryFocus?.unfocus();

                    final String? errorMessage = await provider.submitLeave(
                      type: _selectedType,
                      duration: _duration,
                      reason: _reasonController.text.trim(), 
                      fromDate: _fromDate,
                      toDate: _toDate,
                    );

                    if (!context.mounted) return;

                    if (errorMessage != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(errorMessage), 
                          backgroundColor: AppColors.danger, 
                          behavior: SnackBarBehavior.floating,
                        )
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Leave Request Submitted!"), 
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                        )
                      );                    

                      _reasonController.clear();      

                      setState(() { 
                        _selectedType = 'Annual'; 
                        _duration = 'Full Day';
                        _fromDate = DateTime.now();
                        _toDate = DateTime.now();
                        _formKey = GlobalKey<FormState>(); 
                        
                        // 4. STUCK DAYS FIX: Recalculate days so the label returns to "1 Day(s)"
                        _calculateDays();
                      });
                    }
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

