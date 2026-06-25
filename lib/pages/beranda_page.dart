import 'package:flutter/material.dart';
import 'package:hasnan_latihan2pertemuan4/pertemuan/pertemuan4.dart';
import 'package:hasnan_latihan2pertemuan4/pertemuan/pertemuan5.dart';
import 'package:hasnan_latihan2pertemuan4/pertemuan/pertemuan6.dart';
import 'package:hasnan_latihan2pertemuan4/pertemuan/pertemuan7.dart';
import 'package:hasnan_latihan2pertemuan4/pertemuan/pertemuan13.dart';
import 'package:hasnan_latihan2pertemuan4/pertemuan/pertemuan14.dart';

class BerandaPage extends StatelessWidget {
  final Function({
    required String name,
    required String jobTitle,
    required String company,
    required String location,
    required String description,
  })
  onProfileSubmit;

  const BerandaPage({super.key, required this.onProfileSubmit});

  void _showContextMenu(
    BuildContext context,
    Offset position,
    String itemTitle,
  ) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        const PopupMenuItem<String>(
          value: 'Edit Pertemuan',
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.blue),
              SizedBox(width: 10),
              Text('Edit Pertemuan'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'Hapus Pertemuan',
          child: Row(
            children: [
              Icon(Icons.delete_outline, color: Colors.red),
              SizedBox(width: 10),
              Text('Hapus Pertemuan'),
            ],
          ),
        ),
        const PopupMenuItem<String>(
          value: 'Bagikan',
          child: Row(
            children: [
              Icon(Icons.share_outlined, color: Colors.green),
              SizedBox(width: 10),
              Text('Bagikan'),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fitur $value pada $itemTitle belum tersedia'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Card Pertemuan
    final List<_DashboardItem> items = [
      _DashboardItem(
        title: "Pertemuan 4",
        subtitle: "Form Edit Profile, Toast dan Popup",
        icon: Icons.menu_book,
        iconColor: Colors.blue,
        bgColor: Color(0xFFDCE8F8),
      ),
      _DashboardItem(
        title: "Pertemuan 5",
        subtitle: "List View",
        icon: Icons.menu_book,
        iconColor: Colors.green,
        bgColor: Color(0xFFD6F0D6),
      ),
      _DashboardItem(
        title: "Pertemuan 6",
        subtitle: "Checkbox False, Null dan True",
        icon: Icons.menu_book,
        iconColor: Colors.orange,
        bgColor: Color(0xFFFFF3D6),
      ),
      _DashboardItem(
        title: "Pertemuan 7",
        subtitle: "Radio Button",
        icon: Icons.menu_book,
        iconColor: Colors.purple,
        bgColor: Color(0xFFECD8F8),
      ),
      _DashboardItem(
        title: "Pertemuan 8",
        subtitle: "",
        icon: Icons.menu_book,
        iconColor: Colors.red,
        bgColor: Color(0xFFECD8F8),
      ),
      _DashboardItem(
        title: "Pertemuan 9",
        subtitle: "",
        icon: Icons.menu_book,
        iconColor: Colors.cyan,
        bgColor: Color(0xFFECD8F8),
      ),
      _DashboardItem(
        title: "Pertemuan 13",
        subtitle: "Audio, Video & CRUD Produk",
        icon: Icons.play_circle_fill,
        iconColor: Colors.pink,
        bgColor: Color(0xFFFDE8E9),
      ),
      _DashboardItem(
        title: "Pertemuan 14",
        subtitle: "Navigasi OpenStreetMap",
        icon: Icons.map,
        iconColor: Colors.teal,
        bgColor: Color(0xFFD0F0EC),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "Dashboard",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Opsi Menu',
            onSelected: (String value) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Fitur $value belum tersedia'),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'Edit Semua Pertemuan',
                child: Row(
                  children: [
                    Icon(Icons.edit_note, color: Colors.blue),
                    SizedBox(width: 10),
                    Text('Edit Semua Pertemuan'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'Bantuan',
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: Colors.green),
                    SizedBox(width: 10),
                    Text('Bantuan'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double ratio = constraints.maxWidth > 600 ? 1.6 : 0.95;

          return Padding(
            padding: EdgeInsets.all(16),
            child: GridView.builder(
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: ratio,
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                return GestureDetector(
                  onLongPressStart: (details) {
                    _showContextMenu(
                      context,
                      details.globalPosition,
                      item.title,
                    );
                  },
                  onSecondaryTapDown: (details) {
                    _showContextMenu(
                      context,
                      details.globalPosition,
                      item.title,
                    );
                  },
                  onTap: () {
                    if (index == 0) {
                      // Pertemuan 4
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              Pertemuan4Page(onProfileSubmit: onProfileSubmit),
                        ),
                      );
                    } else if (index == 1) {
                      // Pertemuan 5
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Pertemuan5Page(),
                        ),
                      );
                    } else if (index == 2) {
                      // Pertemuan 6
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Pertemuan6Page(),
                        ),
                      );
                    } else if (index == 3) {
                      // Pertemuan 7
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Pertemuan7Page(),
                        ),
                      );
                    } else if (index == 4) {
                      // Pertemuan 8
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Pertemuan 8 belum tersedia"),
                        ),
                      );
                    } else if (index == 5) {
                      // Pertemuan 9
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Pertemuan 9 belum tersedia"),
                        ),
                      );
                    } else if (index == 6) {
                      // Pertemuan 13
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Pertemuan13Page(),
                        ),
                      );
                    } else if (index == 7) {
                      // Pertemuan 14
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Pertemuan14Page(),
                        ),
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon circle
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: item.bgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            item.icon,
                            color: item.iconColor,
                            size: 32,
                          ),
                        ),
                        SizedBox(height: 14),
                        // Title
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        if (item.subtitle != null) ...[
                          SizedBox(height: 4),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text(
                              item.subtitle!,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black54,
                                height: 1.2,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: PopupMenuButton<String>(
        offset: const Offset(0, -170),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tooltip: 'Menu Pilihan',
        onSelected: (String value) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Fitur $value belum tersedia'),
              duration: const Duration(seconds: 2),
            ),
          );
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          const PopupMenuItem<String>(
            value: 'Tambah Pertemuan',
            child: Row(
              children: [
                Icon(Icons.add_circle_outline, color: Colors.blue),
                SizedBox(width: 10),
                Text('Tambah Pertemuan'),
              ],
            ),
          ),
          const PopupMenuItem<String>(
            value: 'Pengaturan Lanjutan',
            child: Row(
              children: [
                Icon(Icons.settings_outlined, color: Colors.blueGrey),
                SizedBox(width: 10),
                Text('Pengaturan Lanjutan'),
              ],
            ),
          ),
          const PopupMenuItem<String>(
            value: 'Bantuan',
            child: Row(
              children: [
                Icon(Icons.help_outline, color: Colors.green),
                SizedBox(width: 10),
                Text('Bantuan'),
              ],
            ),
          ),
        ],
        child: Material(
          color: Colors.blueAccent,
          shape: const CircleBorder(),
          elevation: 4,
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}

class _DashboardItem {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  _DashboardItem({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });
}
