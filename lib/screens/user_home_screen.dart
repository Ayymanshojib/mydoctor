import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/doctor_model.dart';
import '../services/doctor_service.dart';
import '../theme/app_theme.dart';
import 'doctor_detail_screen.dart';
import 'splash_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _currentTab = 0;
  String _selectedCity = 'All Cities';
  String _selectedSpecialty = 'All';
  String _searchQuery = '';
  final User? user = FirebaseAuth.instance.currentUser;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _fetchUserName();
  }

  void _fetchUserName() async {
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();
      if (doc.exists && mounted) {
        setState(
          () => _userName = (doc.data()?['name'] ?? 'User')
              .toString()
              .split(' ')
              .first,
        );
      }
    }
  }

  List<Doctor> _applyFilters(List<Doctor> doctors) {
    return doctors.where((d) {
      final cityMatch =
          _selectedCity == 'All Cities' || d.city == _selectedCity;
      final specMatch =
          _selectedSpecialty == 'All' || d.specialty == _selectedSpecialty;
      final q = _searchQuery.toLowerCase();
      final searchMatch =
          q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.hospital.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.city.toLowerCase().contains(q);
      return cityMatch && specMatch && searchMatch;
    }).toList();
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const SplashScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentTab,
        children: [_buildHomeTab(), _buildMyBookingsTab(), _buildProfileTab()],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: NavigationBar(
        backgroundColor: Colors.white,
        elevation: 0,
        height: 65,
        indicatorColor: AppColors.primary.withOpacity(0.12),
        selectedIndex: _currentTab,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(
              Icons.calendar_month_rounded,
              color: AppColors.primary,
            ),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── HOME TAB ───────────────────────────
  Widget _buildHomeTab() {
    return StreamBuilder<List<Doctor>>(
      stream: DoctorService.doctorsStream(),
      builder: (context, snapshot) {
        final allDoctors = snapshot.data ?? [];
        final filtered = _applyFilters(allDoctors);
        final availableCities = [
          'All Cities',
          ...allDoctors.map((d) => d.city).toSet().toList()..sort(),
        ];
        final availableSpecialties = [
          'All',
          ...allDoctors.map((d) => d.specialty).toSet().toList()..sort(),
        ];

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(allDoctors)),
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildCityFilter(availableCities)),
            SliverToBoxAdapter(
              child: _buildSpecialtyFilter(availableSpecialties),
            ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🔍', style: TextStyle(fontSize: 50)),
                      const SizedBox(height: 12),
                      const Text(
                        'No doctors found',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your filters',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildDoctorCard(filtered[index]),
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(List<Doctor> doctors) {
    final available = doctors.where((d) => d.isAvailable).length;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      decoration: const BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, ${_userName.isEmpty ? 'there' : _userName} 👋',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Find Your Doctor',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _logout,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatChip('🏥', '${doctors.length} Doctors'),
              const SizedBox(width: 10),
              _buildStatChip('✅', '$available Available'),
              const SizedBox(width: 10),
              _buildStatChip(
                '📍',
                '${doctors.map((d) => d.city).toSet().length} Cities',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String emoji, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          hintText: 'Search doctors, hospitals…',
          hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.textLight),
                  onPressed: () => setState(() => _searchQuery = ''),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildCityFilter(List<String> cities) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        itemCount: cities.length,
        itemBuilder: (context, index) {
          final city = cities[index];
          final isSelected = _selectedCity == city;
          return GestureDetector(
            onTap: () => setState(() => _selectedCity = city),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  if (city != 'All Cities') ...[
                    const Text('📍', style: TextStyle(fontSize: 11)),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    city,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textMid,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpecialtyFilter(List<String> specialties) {
    const icons = {
      'All': '🔎',
      'Cardiologist': '❤️',
      'Neurologist': '🧠',
      'Dermatologist': '🌿',
      'Orthopedic Surgeon': '🦴',
      'Pediatrician': '👶',
      'Psychiatrist': '💬',
      'Gynecologist': '🌸',
      'Ophthalmologist': '👁️',
      'Dentist': '🦷',
      'ENT Specialist': '👂',
      'General Physician': '🩺',
    };
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        itemCount: specialties.length,
        itemBuilder: (context, index) {
          final spec = specialties[index];
          final isSelected = _selectedSpecialty == spec;
          return GestureDetector(
            onTap: () => setState(() => _selectedSpecialty = spec),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.accent : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
                border: Border.all(
                  color: isSelected ? AppColors.accent : Colors.grey.shade200,
                ),
              ),
              child: Row(
                children: [
                  Text(
                    icons[spec] ?? '🩺',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    spec,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textMid,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doc) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DoctorDetailScreen(doctor: doc)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: doc.isAvailable
                        ? [const Color(0xFF0A6EBD), const Color(0xFF00C6AE)]
                        : [Colors.grey.shade300, Colors.grey.shade400],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    doc.avatarEmoji,
                    style: const TextStyle(fontSize: 38),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            doc.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: doc.isAvailable
                                ? AppColors.success.withOpacity(0.1)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            doc.isAvailable ? '● Available' : '● Busy',
                            style: TextStyle(
                              color: doc.isAvailable
                                  ? AppColors.success
                                  : Colors.grey.shade500,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doc.specialty,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_hospital_outlined,
                          size: 13,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            doc.hospital,
                            style: const TextStyle(
                              color: AppColors.textMid,
                              fontSize: 12,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${doc.location}, ${doc.city}',
                          style: const TextStyle(
                            color: AppColors.textMid,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '${doc.rating}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          ' (${doc.reviewCount})',
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${doc.experience} yrs',
                          style: const TextStyle(
                            color: AppColors.textMid,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            doc.consultFee == 0
                                ? 'FREE'
                                : '₹${doc.consultFee.toInt()}',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────── MY BOOKINGS TAB ───────────────────────────
  // ── BOOKINGS FILTER STATE ──
  String _bookingFilter = 'All';

  Widget _buildMyBookingsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: user?.uid)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        final allDocs = (snapshot.data?.docs ?? [])
            .map((d) => {'id': d.id, ...d.data() as Map<String, dynamic>})
            .toList();

        final pending = allDocs.where((b) => b['status'] == 'Pending').toList();
        final confirmed = allDocs
            .where((b) => b['status'] == 'Confirmed')
            .toList();
        final cancelled = allDocs
            .where((b) => b['status'] == 'Cancelled')
            .toList();

        final active = allDocs
            .where(
              (b) => b['status'] == 'Pending' || b['status'] == 'Confirmed',
            )
            .toList();
        final history = allDocs
            .where((b) => b['status'] == 'Cancelled')
            .toList();

        List<Map<String, dynamic>> filtered;
        switch (_bookingFilter) {
          case 'Pending':
            filtered = pending;
            break;
          case 'Confirmed':
            filtered = confirmed;
            break;
          case 'Cancelled':
            filtered = cancelled;
            break;
          default:
            filtered = allDocs;
        }

        return CustomScrollView(
          slivers: [
            // ── Premium Header ──
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'My Appointments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${allDocs.length} total appointments',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Summary chips
                    Row(
                      children: [
                        _bookingStatChip(
                          '⏳',
                          '${pending.length}',
                          'Pending',
                          const Color(0xFFF59E0B),
                        ),
                        const SizedBox(width: 10),
                        _bookingStatChip(
                          '✅',
                          '${confirmed.length}',
                          'Confirmed',
                          const Color(0xFF22C55E),
                        ),
                        const SizedBox(width: 10),
                        _bookingStatChip(
                          '❌',
                          '${cancelled.length}',
                          'Cancelled',
                          const Color(0xFFEF4444),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Filter tabs
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['All', 'Pending', 'Confirmed', 'Cancelled']
                            .map((f) {
                              final isSel = _bookingFilter == f;
                              return GestureDetector(
                                onTap: () => setState(() => _bookingFilter = f),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSel
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(22),
                                  ),
                                  child: Text(
                                    f,
                                    style: TextStyle(
                                      color: isSel
                                          ? AppColors.primary
                                          : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              );
                            })
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Loading state ──
            if (snapshot.connectionState == ConnectionState.waiting)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            // ── Empty state ──
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text('🗓️', style: TextStyle(fontSize: 48)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _bookingFilter == 'All'
                            ? 'No appointments yet'
                            : 'No ${_bookingFilter.toLowerCase()} appointments',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _bookingFilter == 'All'
                            ? 'Book your first appointment with a top doctor'
                            : 'Try switching to a different filter',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textMid,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 28),
                      if (_bookingFilter == 'All')
                        SizedBox(
                          width: 200,
                          child: ElevatedButton.icon(
                            onPressed: () => setState(() => _currentTab = 0),
                            icon: const Icon(Icons.search_rounded),
                            label: const Text('Find Doctors'),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            // ── Booking Status & History Sections ──
            else if (_bookingFilter == 'All') ...[
              if (active.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: Row(
                      children: [
                        Text(
                          'Recent Status',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.flash_on, color: AppColors.accent, size: 20),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _buildPremiumBookingCard(active[i]),
                      childCount: active.length,
                    ),
                  ),
                ),
              ],
              if (history.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 24, 20, 10),
                    child: Text(
                      'Booking History',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _buildPremiumBookingCard(history[i]),
                      childCount: history.length,
                    ),
                  ),
                ),
              ],
            ] else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) => _buildPremiumBookingCard(filtered[i]),
                    childCount: filtered.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _bookingStatChip(
    String emoji,
    String count,
    String label,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  label,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.75),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBookingCard(Map<String, dynamic> data) {
    final String doctorName = data['doctorName'] ?? 'Unknown Doctor';
    final String date = data['date'] ?? '';
    final String time = data['time'] ?? '';
    final String status = data['status'] ?? 'Pending';
    final String specialty = data['specialty'] ?? '';
    final String hospital = data['hospital'] ?? '';
    final String location = data['location'] ?? '';
    final String city = data['city'] ?? '';
    final String emoji = data['doctorEmoji'] ?? '👨\u200d⚕️';
    final double fee = (data['fee'] ?? 0).toDouble();

    // Status config
    Color sc;
    Color sbg;
    IconData si;
    String sLabel;
    String sMessage;
    List<Color> gradColors;
    switch (status.toLowerCase()) {
      case 'confirmed':
        sc = const Color(0xFF22C55E);
        sbg = const Color(0xFFDCFCE7);
        si = Icons.check_circle_rounded;
        sLabel = 'Confirmed';
        sMessage =
            '🎉 Great! Your appointment is confirmed. Please arrive 10 mins early.';
        gradColors = [const Color(0xFF22C55E), const Color(0xFF16A34A)];
        break;
      case 'cancelled':
        sc = const Color(0xFFEF4444);
        sbg = const Color(0xFFFEE2E2);
        si = Icons.cancel_rounded;
        sLabel = 'Cancelled';
        sMessage = '❌ This appointment was cancelled. Book a new one anytime.';
        gradColors = [const Color(0xFFEF4444), const Color(0xFFDC2626)];
        break;
      default:
        sc = const Color(0xFFF59E0B);
        sbg = const Color(0xFFFEF3C7);
        si = Icons.schedule_rounded;
        sLabel = 'Pending';
        sMessage = '⏳ Awaiting admin confirmation. We will notify you shortly.';
        gradColors = [const Color(0xFFF59E0B), const Color(0xFFD97706)];
    }

    // Step progress: 0=Booked, 1=Pending Review, 2=Confirmed
    int stepDone;
    switch (status.toLowerCase()) {
      case 'confirmed':
        stepDone = 2;
        break;
      case 'cancelled':
        stepDone = -1;
        break;
      default:
        stepDone = 1;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: sc.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: sc.withOpacity(0.15), width: 1.5),
      ),
      child: Column(
        children: [
          // ── Top accent strip ──
          Container(
            height: 5,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradColors),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
            ),
          ),

          // ── Doctor info ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: sc.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 32)),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              doctorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: sbg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(si, color: sc, size: 12),
                                const SizedBox(width: 4),
                                Text(
                                  sLabel,
                                  style: TextStyle(
                                    color: sc,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      if (specialty.isNotEmpty)
                        Text(
                          specialty,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (hospital.isNotEmpty)
                        Text(
                          hospital,
                          style: const TextStyle(
                            color: AppColors.textMid,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      if (location.isNotEmpty || city.isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 11,
                              color: AppColors.textLight,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${location.isNotEmpty ? location : city}',
                              style: const TextStyle(
                                color: AppColors.textLight,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Appointment details row ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _apptDetail(
                      Icons.calendar_today_rounded,
                      'Date',
                      date,
                      AppColors.primary,
                    ),
                  ),
                  Container(width: 1, height: 36, color: Colors.grey.shade200),
                  Expanded(
                    child: _apptDetail(
                      Icons.access_time_rounded,
                      'Time',
                      time,
                      AppColors.accent,
                    ),
                  ),
                  Container(width: 1, height: 36, color: Colors.grey.shade200),
                  Expanded(
                    child: _apptDetail(
                      Icons.payments_rounded,
                      'Fee',
                      fee == 0 ? 'Free' : '₹${fee.toInt()}',
                      AppColors.success,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Status timeline (hide for cancelled) ──
          if (status.toLowerCase() != 'cancelled') ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Appointment Status',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: AppColors.textMid,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _stepDot(0, stepDone, '📋', 'Booked'),
                      _stepLine(0, stepDone),
                      _stepDot(1, stepDone, '⏳', 'Review'),
                      _stepLine(1, stepDone),
                      _stepDot(2, stepDone, '✅', 'Confirmed'),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // ── Status message banner ──
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: sbg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: sc.withOpacity(0.2)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(si, color: sc, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sMessage,
                      style: TextStyle(
                        color: sc,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _apptDetail(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: AppColors.textLight, fontSize: 10),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _stepDot(int step, int done, String emoji, String label) {
    final isActive = done >= step;
    final isCurrent = done == step;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: isCurrent ? 40 : 34,
          height: isCurrent ? 40 : 34,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? AppColors.primary.withOpacity(0.1)
                : Colors.grey.shade100,
            border: Border.all(
              color: isActive ? AppColors.primary : Colors.grey.shade300,
              width: isCurrent ? 2.5 : 1.5,
            ),
          ),
          child: Center(
            child: Text(emoji, style: TextStyle(fontSize: isCurrent ? 18 : 15)),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: isActive ? AppColors.primary : AppColors.textLight,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _stepLine(int step, int done) {
    final isActive = done > step;
    return Expanded(
      child: Container(
        height: 2.5,
        margin: const EdgeInsets.only(bottom: 22),
        decoration: BoxDecoration(
          gradient: isActive
              ? const LinearGradient(
                  colors: [AppColors.primary, AppColors.accent],
                )
              : null,
          color: isActive ? null : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  // ─────────────────────────── PROFILE TAB ───────────────────────────
  Widget _buildProfileTab() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        final name = data['name'] ?? 'User';
        final email = data['email'] ?? user?.email ?? '';
        final phone = data['phone'] ?? '';
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 8),
                  _buildProfileTile(
                    Icons.person_outline_rounded,
                    'Full Name',
                    name,
                  ),
                  _buildProfileTile(Icons.email_outlined, 'Email', email),
                  if (phone.isNotEmpty)
                    _buildProfileTile(Icons.phone_outlined, 'Phone', phone),
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: _logout,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.error.withOpacity(0.2),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.logout_rounded, color: AppColors.error),
                          SizedBox(width: 12),
                          Text(
                            'Logout',
                            style: TextStyle(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildProfileTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: AppColors.textMid, fontSize: 12),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
