import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../screens/auth/login_screen.dart';
import '../../../../services/auth_service.dart';
import '../../../../utils/app_colors.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../domain/models/dashboard_data.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../widgets/announcements_card.dart';
import '../../widgets/attendance_summary_card.dart';
import '../../widgets/pending_homework_card.dart';
import '../../widgets/quick_actions_grid.dart';
import '../../widgets/student_greeting_card.dart';
import '../../widgets/today_timetable_card.dart';
import '../../../attendance/presentation/screens/attendance_screen.dart';
import '../../../homework/presentation/screens/homework_screen.dart';
import '../../../timetable/presentation/screens/timetable_screen.dart';

/// The main dashboard screen housing the primary home feed and the bottom navigation.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DashboardRepository _repository = DashboardRepositoryImpl();
  int _currentTabIndex = 0;
  bool _isSeeding = false;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _checkAuthAndSeed();
  }

  /// Verifies current session is active and seeds initial data in Firestore if empty.
  Future<void> _checkAuthAndSeed() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _redirectToLogin();
      return;
    }

    setState(() => _isSeeding = true);
    try {
      // Seed data if empty (using default class 10-A)
      await _repository.seedMockDataIfEmpty(user.uid, classId: '10-A');
    } catch (e) {
      print('[DashboardScreen] Seeding error: $e');
    } finally {
      if (mounted) {
        setState(() => _isSeeding = false);
      }
    }
  }

  void _redirectToLogin() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    });
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to sign out from the Student App?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
              minimumSize: const Size(80, 36),
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await AuthService.instance.signOut();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sign out failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _isSeeding
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Preparing your classroom dashboard...',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              )
            : StreamBuilder<StudentProfile>(
                stream: _repository.getStudentProfile(user.uid),
                builder: (context, profileSnap) {
                  if (profileSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (profileSnap.hasError) {
                    return _buildErrorState(profileSnap.error.toString());
                  }

                  final profile = profileSnap.data;
                  if (profile == null) {
                    return _buildEmptyState('No student profile found.');
                  }

                  return IndexedStack(
                    index: _currentTabIndex,
                    children: [
                      _buildHomeFeed(user.uid, profile),
                      _buildTimetableFeed(user.uid, profile),
                      _buildHomeworkFeed(user.uid, profile),
                      _buildProfileFeed(user),
                    ],
                  );
                },
              ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.divider.withOpacity(0.5), width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentTabIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentTabIndex = index;
            });
          },
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primarySurface,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today_rounded, color: AppColors.primary),
              label: 'Timetable',
            ),
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded, color: AppColors.primary),
              label: 'Homework',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Home Feed
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildHomeFeed(String uid, StudentProfile profile) {
    final classId = profile.classId;
    final String dayOfWeek = DateFormat('EEEE').format(DateTime.now());

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Card
          StudentGreetingCard(
            profile: profile,
            onLogout: _isLoggingOut ? null : _handleLogout,
          ),
          const SizedBox(height: 24),

          // Attendance Summary
          StreamBuilder<AttendanceSummary>(
            stream: _repository.getAttendanceSummary(uid),
            builder: (context, attendanceSnap) {
              if (attendanceSnap.connectionState == ConnectionState.waiting) {
                return _buildPanelPlaceholder('Attendance Summary');
              }
              if (attendanceSnap.hasError) {
                return _buildPanelError('Attendance Summary', attendanceSnap.error.toString());
              }
              final attendance = attendanceSnap.data;
              return attendance == null
                  ? _buildPanelEmpty('Attendance Summary')
                  : AttendanceSummaryCard(summary: attendance);
            },
          ),
          const SizedBox(height: 24),

          // Quick Actions
          QuickActionsGrid(
            onActionTap: (type) {
              switch (type) {
                case QuickActionType.attendance:
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AttendanceScreen()),
                  );
                  break;
                case QuickActionType.timetable:
                  setState(() => _currentTabIndex = 1);
                  break;
                case QuickActionType.homework:
                  setState(() => _currentTabIndex = 2);
                  break;
                case QuickActionType.announcements:
                  // Scroll down to announcements or show message
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Viewing announcements list on Home tab.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                  break;
              }
            },
          ),
          const SizedBox(height: 24),

          // Today's Timetable
          StreamBuilder<List<TimetablePeriod>>(
            stream: _repository.getTodayTimetable(classId, dayOfWeek),
            builder: (context, timetableSnap) {
              if (timetableSnap.connectionState == ConnectionState.waiting) {
                return _buildPanelPlaceholder('Today\'s Timetable');
              }
              if (timetableSnap.hasError) {
                return _buildPanelError('Today\'s Timetable', timetableSnap.error.toString());
              }
              final periods = timetableSnap.data ?? [];
              return TodayTimetableCard(
                periods: periods,
                dayOfWeek: dayOfWeek,
              );
            },
          ),
          const SizedBox(height: 24),

          // Pending Homework
          StreamBuilder<List<HomeworkItem>>(
            stream: _repository.getPendingHomework(classId, uid),
            builder: (context, homeworkSnap) {
              if (homeworkSnap.connectionState == ConnectionState.waiting) {
                return _buildPanelPlaceholder('Pending Homework');
              }
              if (homeworkSnap.hasError) {
                return _buildPanelError('Pending Homework', homeworkSnap.error.toString());
              }
              final homeworkList = homeworkSnap.data ?? [];
              return PendingHomeworkCard(
                homework: homeworkList,
                studentUid: uid,
                onToggleCompletion: (homeworkId, isCompleted) async {
                  // Trigger real-time update in Firestore
                  try {
                    await _repository.toggleHomeworkCompletion(homeworkId, uid, isCompleted);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Homework marked as completed!'),
                          backgroundColor: AppColors.success,
                          duration: Duration(seconds: 2),
                        ),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to update homework: $e'),
                          backgroundColor: AppColors.error,
                        ),
                      );
                    }
                  }
                },
              );
            },
          ),
          const SizedBox(height: 24),

          // Announcements
          StreamBuilder<List<AnnouncementItem>>(
            stream: _repository.getAnnouncements(classId),
            builder: (context, announcementsSnap) {
              if (announcementsSnap.connectionState == ConnectionState.waiting) {
                return _buildPanelPlaceholder('Announcements');
              }
              if (announcementsSnap.hasError) {
                return _buildPanelError('Announcements', announcementsSnap.error.toString());
              }
              final announcements = announcementsSnap.data ?? [];
              return AnnouncementsCard(announcements: announcements);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Placeholder Feeds (Tabs 1 & 2)
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildTimetableFeed(String uid, StudentProfile profile) {
    return TimetableScreen(
      classId: profile.classId,
      studentUid: uid,
    );
  }

  Widget _buildHomeworkFeed(String uid, StudentProfile profile) {
    return HomeworkScreen(
      classId: profile.classId,
      studentUid: uid,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Profile Feed (Tab 3)
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildProfileFeed(User user) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Profile Picture
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 56,
                  backgroundColor: AppColors.primarySurface,
                  backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                  child: user.photoURL == null
                      ? const Icon(Icons.person_rounded, size: 56, color: AppColors.primary)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_rounded,
                      size: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Student details
          Text(
            user.displayName ?? 'Student User',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            user.email ?? '',
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),

          // Details List
          _buildProfileDetailTile(Icons.school_rounded, 'School', 'Ryan International School'),
          _buildProfileDetailTile(Icons.class_rounded, 'Class Section', '10-A (Secondary)'),
          _buildProfileDetailTile(Icons.tag_rounded, 'Admission Number', 'RIS-2026-0042'),
          _buildProfileDetailTile(Icons.info_outline_rounded, 'App Version', '1.0.0 (Release)'),

          const SizedBox(height: 48),

          // Logout Button
          ElevatedButton.icon(
            onPressed: _isLoggingOut ? null : _handleLogout,
            icon: _isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.logout_rounded, color: Colors.white),
            label: Text(_isLoggingOut ? 'Signing Out...' : 'Sign Out Account'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shadowColor: AppColors.error.withOpacity(0.2),
              minimumSize: const Size(double.infinity, 54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileDetailTile(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHint,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // State Builders
  // ─────────────────────────────────────────────────────────────────────────────

  Widget _buildTabPlaceholder({
    required String title,
    required IconData icon,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            const Text(
              'Failed to Load Dashboard',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _checkAuthAndSeed,
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.folder_open_rounded, color: AppColors.textHint, size: 48),
            const SizedBox(height: 16),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPanelPlaceholder(String name) {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildPanelError(String name, String error) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: AppColors.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Error loading $name: $error',
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelEmpty(String name) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Center(
        child: Text(
          'No data available for $name',
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
