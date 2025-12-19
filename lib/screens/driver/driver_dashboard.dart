import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/request_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/request_provider.dart';
import '../../services/tsp_solver_service.dart';
import '../../utils/colors.dart';
import '../../widgets/custom_card.dart';
import '../auth/login_screen.dart';
import 'optimized_route_map_screen.dart';

class DriverDashboard extends StatefulWidget {
  const DriverDashboard({super.key});

  @override
  State<DriverDashboard> createState() => _DriverDashboardState();
}

class _DriverDashboardState extends State<DriverDashboard> {
  final TspSolverService _tspSolver = TspSolverService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RequestProvider>(context, listen: false).loadRequests();
    });
  }

  void _optimizeAndShowRoute(List<RequestModel> requests) async {
    if (requests.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('At least 2 requests needed.')));
      return;
    }

    showDialog(context: context, barrierDismissible: false, builder: (ctx) => const Dialog(child: Padding(padding: EdgeInsets.all(20.0), child: Row(mainAxisSize: MainAxisSize.min, children: [CircularProgressIndicator(), SizedBox(width: 20), Text("Optimizing...")]))));

    try {
      final optimizedRoute = await _tspSolver.solve(requests);
      if (mounted) Navigator.pop(context); // Dismiss dialog
      if (mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => OptimizedRouteMapScreen(optimizedRequests: optimizedRoute)));
      }
    } catch (e) {
      if (mounted) Navigator.pop(context); // Dismiss dialog on error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => Provider.of<RequestProvider>(context, listen: false).loadRequests(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(),
                _buildQuickStats(),
                _buildRouteOptimization(), // Moved before the list for better visibility
                _buildAssignedRequests(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Consumer<AuthProvider>(builder: (context, auth, child) {
      return Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.success, AppColors.primary])),
        padding: const EdgeInsets.all(24.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Driver Dashboard', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Hello, ${auth.user?.name ?? 'Driver'}!', style: const TextStyle(color: Colors.white70, fontSize: 16)),
              ],
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) async {
                if (value == 'logout') {
                  await Provider.of<AuthProvider>(context, listen: false).logout();
                  if(mounted) Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
                }
              },
              itemBuilder: (context) => [const PopupMenuItem(value: 'logout', child: Text('Logout'))],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildQuickStats() {
    return Consumer<RequestProvider>(builder: (context, reqProvider, child) {
      final assigned = reqProvider.requests.where((r) => r.status == RequestStatus.inProgress).length;
      final completed = reqProvider.requests.where((r) => r.status == RequestStatus.completed && r.updatedAt.day == DateTime.now().day).length;
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Today's Overview", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _buildStatCard('Assigned', assigned.toString(), Icons.assignment, AppColors.info)),
              const SizedBox(width: 12),
              Expanded(child: _buildStatCard('Completed', completed.toString(), Icons.check_circle, AppColors.success)),
            ]),
          ],
        ),
      );
    });
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return CustomCard(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Icon(icon, color: color, size: 24), Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color))]), const SizedBox(height: 8), Text(title, style: const TextStyle(fontSize: 14, color: AppColors.textSecondary))])));
  }

  Widget _buildRouteOptimization() {
    return Consumer<RequestProvider>(builder: (context, reqProvider, child) {
      final assignedRequests = reqProvider.requests.where((r) => r.status == RequestStatus.inProgress).toList();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route Optimization', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            CustomCard(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.alt_route_rounded, size: 48, color: AppColors.primary),
                    const SizedBox(height: 12),
                    Text('Calculate an optimized route for your ${assignedRequests.length} assigned collections.', textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: AppColors.textSecondary)),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('Calculate & View Route'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12), textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold), disabledBackgroundColor: Colors.grey[300]),
                      onPressed: assignedRequests.length < 2 ? null : () => _optimizeAndShowRoute(assignedRequests),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildAssignedRequests() {
    return Consumer<RequestProvider>(builder: (context, reqProvider, child) {
      final assignedRequests = reqProvider.requests.where((r) => r.status == RequestStatus.inProgress).toList();
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Assigned Collections', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            if (reqProvider.isLoading) const Center(child: CircularProgressIndicator())
            else if (assignedRequests.isEmpty) CustomCard(child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [Icon(Icons.inbox_outlined, size: 48, color: Colors.grey[400]), const SizedBox(height: 16), const Text('No assigned collections.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500))])) )
            else ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: assignedRequests.length,
                itemBuilder: (context, index) {
                  final request = assignedRequests[index];
                  return CustomCard(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: AppColors.warning.withOpacity(0.2), child: const Icon(Icons.local_shipping, color: AppColors.warning)),
                      title: Text(request.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(request.address, style: const TextStyle(color: AppColors.textSecondary)),
                    ),
                  );
                },
              ),
          ],
        ),
      );
    });
  }
}
