import 'package:flutter/material.dart';
import '../models/item_model.dart';
import 'login_screen.dart';

class AdminDashboardPage extends StatefulWidget {
  final bool isSuperAdmin;

  const AdminDashboardPage({super.key, required this.isSuperAdmin});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int selectedTab = 0;

  static const pink = Color(0xFFFF69B4);
  static const mauve = Color(0xFFAD3675);

  void logout() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Konfirmasi Logout',
          style: TextStyle(color: mauve, fontWeight: FontWeight.bold),
        ),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: pink,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text('Ya, Keluar'),
          ),
        ],
      ),
    );
  }

  void approveAccount(Account account) {
    if (!widget.isSuperAdmin) return;

    setState(() {
      AccountStore.approveAccount(account);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Akun ${account.username} disetujui.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void showItemDetail(TaskItem item) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          item.name,
          style: const TextStyle(color: mauve, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${item.category}'),
            const SizedBox(height: 8),
            Text('Status: ${item.status}'),
            const SizedBox(height: 8),
            Text('Deskripsi: ${item.description}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingUsers = AccountStore.pendingAccounts;
    final items = ItemStore.items;
    final isSuper = widget.isSuperAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSuper ? 'Super Admin Dashboard' : 'Admin Dashboard'),
        actions: [
          IconButton(
            onPressed: logout,
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF7FA), Color(0xFFFFE0ED), Color(0xFFF3E5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.admin_panel_settings_rounded,
                    color: mauve,
                    size: 42,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isSuper
                              ? 'Selamat Datang, Super Admin!'
                              : 'Selamat Datang, Admin!',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: mauve,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          isSuper
                              ? 'Kelola akun dan pantau data aplikasi.'
                              : 'Pantau data Task & Inventory.',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Statistik
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  if (isSuper) ...[
                    Expanded(
                      child: _statCard(
                        'Menunggu Persetujuan',
                        '${pendingUsers.length}',
                        Icons.people_alt_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: _statCard(
                      'Total Item',
                      '${items.length}',
                      Icons.inventory_2_rounded,
                    ),
                  ),
                ],
              ),
            ),

            // Menu hanya untuk Super Admin
            if (isSuper)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: _tabButton('Persetujuan Akun', 0)),
                    const SizedBox(width: 10),
                    Expanded(child: _tabButton('Data Item', 1)),
                  ],
                ),
              ),

            // Judul untuk Admin biasa
            if (!isSuper)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Data Task & Inventory',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: mauve,
                  ),
                ),
              ),

            Expanded(
              child: isSuper && selectedTab == 0
                  ? _buildApprovalList(pendingUsers)
                  : _buildItemList(items),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: pink, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: mauve,
            ),
          ),
          Text(title, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _tabButton(String title, int index) {
    final selected = selectedTab == index;

    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedTab = index;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: selected ? pink : Colors.white,
        foregroundColor: selected ? Colors.white : mauve,
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      child: Text(title, textAlign: TextAlign.center),
    );
  }

  // Persetujuan akun hanya untuk Super Admin
  Widget _buildApprovalList(List<Account> accounts) {
    if (!widget.isSuperAdmin) {
      return const SizedBox.shrink();
    }

    if (accounts.isEmpty) {
      return const Center(
        child: Text('Tidak ada akun yang menunggu persetujuan.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: accounts.length,
      itemBuilder: (context, index) {
        final account = accounts[index];

        return Card(
          color: Colors.white,
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFE0ED),
              child: Icon(Icons.person, color: mauve),
            ),
            title: Text(account.username),
            subtitle: Text('Role: ${account.role}'),
            trailing: IconButton(
              tooltip: 'Setujui akun',
              onPressed: () => approveAccount(account),
              icon: const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 30,
              ),
            ),
          ),
        );
      },
    );
  }

  // Super Admin dan Admin biasa sama-sama bisa melihat detail item
  Widget _buildItemList(List<TaskItem> items) {
    if (items.isEmpty) {
      return const Center(child: Text('Belum ada data item.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return Card(
          color: Colors.white,
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Color(0xFFFFE0ED),
              child: Icon(Icons.inventory_2_rounded, color: mauve),
            ),
            title: Text(item.name),
            subtitle: Text('${item.category} • ${item.status}'),
            trailing: IconButton(
              tooltip: 'Lihat detail',
              onPressed: () => showItemDetail(item),
              icon: const Icon(Icons.visibility, color: mauve),
            ),
            onTap: () => showItemDetail(item),
          ),
        );
      },
    );
  }
}
