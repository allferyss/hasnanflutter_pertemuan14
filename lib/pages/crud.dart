import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cherry_toast/cherry_toast.dart';
import 'package:cherry_toast/resources/arrays.dart';

class Product {
  String id;
  String name;
  double price;
  String description;
  String imagePath; // URL online atau aset lokal

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imagePath,
  });
}

class CrudPage extends StatefulWidget {
  const CrudPage({super.key});

  @override
  State<CrudPage> createState() => _CrudPageState();
}

class _CrudPageState extends State<CrudPage> {
  // Pre-populated product list for premium first look
  final List<Product> _products = [
    Product(
      id: "1",
      name: "MacBook Pro M3 Max",
      price: 49999000,
      description:
          "Laptop Apple super bertenaga dengan chip M3 Max, memori 36GB, SSD 1TB, untuk performa coding dan video editing ekstrem.",
      imagePath:
          "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600&auto=format&fit=crop&q=60",
    ),
    Product(
      id: "2",
      name: "iPhone 15 Pro Max",
      price: 24999000,
      description:
          "Desain titanium tangguh, chip A17 Pro revolusioner, tombol Tindakan yang dapat disesuaikan, dan sistem kamera zoom 5x.",
      imagePath:
          "https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?w=600&auto=format&fit=crop&q=60",
    ),
    Product(
      id: "3",
      name: "Sony WH-1000XM5",
      price: 5499000,
      description:
          "Headphone wireless Noise Cancelling premium terbaik dengan kualitas audio resolusi tinggi dan daya tahan baterai hingga 30 jam.",
      imagePath:
          "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&auto=format&fit=crop&q=60",
    ),
  ];

  // Pilihan galeri gambar bawaan (mock gallery) yang bebas CORS
  final List<Map<String, String>> _mockGalleryImages = [
    {
      "name": "Laptop",
      "url":
          "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Smartphone",
      "url":
          "https://images.unsplash.com/photo-1510557880182-3d4d3cba35a5?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Headphone",
      "url":
          "https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Kamera",
      "url":
          "https://images.unsplash.com/photo-1516035069371-29a1b244cc32?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Smartwatch",
      "url":
          "https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Keyboard",
      "url":
          "https://images.unsplash.com/photo-1587829741301-dc798b83add3?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Mouse",
      "url":
          "https://images.unsplash.com/photo-1615663245857-ac93bb7c39e7?w=600&auto=format&fit=crop&q=60",
    },
    {
      "name": "Monitor",
      "url":
          "https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?w=600&auto=format&fit=crop&q=60",
    },
  ];

  // Search controller
  final TextEditingController _searchController = TextEditingController();
  List<Product> _filteredProducts = [];

  @override
  void initState() {
    super.initState();
    _filteredProducts = List.from(_products);
    _searchController.addListener(_filterProducts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.description.toLowerCase().contains(query);
      }).toList();
    });
  }

  // Format Currency
  String _formatRupiah(double value) {
    String valueStr = value.toInt().toString();
    String formatted = "";
    int count = 0;
    for (int i = valueStr.length - 1; i >= 0; i--) {
      formatted = valueStr[i] + formatted;
      count++;
      if (count == 3 && i != 0) {
        formatted = ".$formatted";
        count = 0;
      }
    }
    return "Rp $formatted";
  }

  // Show Product Form Dialog (Create / Update)
  void _showProductForm({Product? product}) {
    final isEdit = product != null;
    final nameController = TextEditingController(
      text: isEdit ? product.name : "",
    );
    final priceController = TextEditingController(
      text: isEdit ? product.price.toInt().toString() : "",
    );
    final descController = TextEditingController(
      text: isEdit ? product.description : "",
    );
    final urlController = TextEditingController(
      text: isEdit ? product.imagePath : "",
    );

    String localImagePath = isEdit ? product.imagePath : "";

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 20,
                left: 20,
                right: 20,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Center(
                        child: Container(
                          width: 50,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        isEdit ? "Ubah Detail Produk" : "Tambah Produk Baru",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Product Name field
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: "Nama Produk",
                          prefixIcon: const Icon(Icons.shopping_bag_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? "Nama produk tidak boleh kosong"
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Price field
                      TextFormField(
                        controller: priceController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Harga Produk (Rp)",
                          prefixIcon: const Icon(
                            Icons.monetization_on_outlined,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Harga tidak boleh kosong";
                          }
                          if (double.tryParse(value) == null) {
                            return "Harga harus berupa angka valid";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      // Description field
                      TextFormField(
                        controller: descController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: "Deskripsi Produk",
                          prefixIcon: const Icon(Icons.description_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? "Deskripsi tidak boleh kosong"
                            : null,
                      ),
                      const SizedBox(height: 14),

                      // Image Selector Option
                      const Text(
                        "Pilih Gambar Produk dari Galeri Bawaan",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Mock Gallery Horizontal List
                      SizedBox(
                        height: 60,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _mockGalleryImages.length,
                          itemBuilder: (context, index) {
                            final image = _mockGalleryImages[index];
                            final isSelected = localImagePath == image["url"];
                            return GestureDetector(
                              onTap: () {
                                setModalState(() {
                                  localImagePath = image["url"]!;
                                  urlController.text = image["url"]!;
                                });
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 10),
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSelected
                                        ? Colors.blueAccent
                                        : Colors.grey[300]!,
                                    width: isSelected ? 3 : 1,
                                  ),
                                  image: DecorationImage(
                                    image: NetworkImage(image["url"]!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Image Preview Frame
                      Container(
                        width: double.infinity,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: localImagePath.isNotEmpty
                            ? Stack(
                                children: [
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: _buildProductImage(localImagePath),
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.black54,
                                      radius: 16,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          setModalState(() {
                                            localImagePath = "";
                                            urlController.clear();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.image_search_outlined,
                                      size: 40,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "Belum ada foto terpilih",
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(height: 14),

                      // Web/URL fallback Input field
                      TextFormField(
                        controller: urlController,
                        onChanged: (val) {
                          setModalState(() {
                            localImagePath = val.trim();
                          });
                        },
                        decoration: InputDecoration(
                          labelText: "Atau masukkan URL Gambar Kustom",
                          hintText: "https://example.com/gambar.jpg",
                          prefixIcon: const Icon(Icons.link),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              final name = nameController.text.trim();
                              final price = double.parse(priceController.text);
                              final desc = descController.text.trim();

                              setState(() {
                                if (isEdit) {
                                  // Update Product
                                  product.name = name;
                                  product.price = price;
                                  product.description = desc;
                                  product.imagePath = localImagePath;
                                } else {
                                  // Create Product
                                  _products.add(
                                    Product(
                                      id: DateTime.now().millisecondsSinceEpoch
                                          .toString(),
                                      name: name,
                                      price: price,
                                      description: desc,
                                      imagePath: localImagePath,
                                    ),
                                  );
                                }
                                _filterProducts(); // update filter list
                              });

                              Navigator.pop(context);

                              CherryToast.success(
                                animationType: AnimationType.fromTop,
                                title: Text(
                                  isEdit
                                      ? "Produk Diperbarui"
                                      : "Produk Ditambahkan",
                                ),
                                description: Text(
                                  isEdit
                                      ? "$name telah berhasil diubah."
                                      : "$name telah masuk ke katalog.",
                                ),
                                toastDuration: const Duration(seconds: 3),
                              ).show(context);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isEdit ? "Simpan Perubahan" : "Simpan Produk",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // Delete product action with dialog confirmation
  void _deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.redAccent),
              SizedBox(width: 8),
              Text("Hapus Produk?"),
            ],
          ),
          content: Text(
            "Apakah Anda yakin ingin menghapus produk '${product.name}'? Tindakan ini tidak dapat dibatalkan.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _products.removeWhere((p) => p.id == product.id);
                  _filterProducts();
                });
                Navigator.pop(context);

                CherryToast.warning(
                  animationType: AnimationType.fromTop,
                  title: const Text("Produk Dihapus"),
                  description: Text(
                    "${product.name} telah dikeluarkan dari sistem.",
                  ),
                  toastDuration: const Duration(seconds: 3),
                ).show(context);
              },
              child: const Text(
                "Hapus",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Robust cross-platform image visualizer helper
  Widget _buildProductImage(String path) {
    if (path.isEmpty) {
      return Container(
        color: Colors.blueAccent.withValues(alpha: 0.05),
        child: const Icon(
          Icons.shopping_bag_outlined,
          size: 40,
          color: Colors.blueAccent,
        ),
      );
    }
    if (path.startsWith('http://') ||
        path.startsWith('https://') ||
        path.startsWith('blob:')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: const Icon(
              Icons.broken_image_outlined,
              size: 40,
              color: Colors.grey,
            ),
          );
        },
      );
    }

    // Load from local file path (safely handles web context)
    if (kIsWeb) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: const Icon(
              Icons.broken_image_outlined,
              size: 40,
              color: Colors.grey,
            ),
          );
        },
      );
    }

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[200],
          child: const Icon(
            Icons.broken_image_outlined,
            size: 40,
            color: Colors.grey,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          "CRUD Produk",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // Search & Info Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: "Cari produk...",
                        prefixIcon: Icon(Icons.search, size: 20),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Product List
          Expanded(
            child: _filteredProducts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          "Tidak ada produk ditemukan",
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredProducts.length,
                    itemBuilder: (context, index) {
                      final product = _filteredProducts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          border: Border.all(color: Colors.grey[100]!),
                        ),
                        child: Row(
                          children: [
                            // Product Image (Left)
                            Container(
                              width: 100,
                              height: 100,
                              decoration: const BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(16),
                                  bottomLeft: Radius.circular(16),
                                ),
                                child: _buildProductImage(product.imagePath),
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Product details (Middle)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _formatRupiah(product.price),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blueAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      product.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[600],
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),

                            // Action buttons (Right)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: Colors.blue,
                                    size: 22,
                                  ),
                                  onPressed: () =>
                                      _showProductForm(product: product),
                                  tooltip: "Ubah Produk",
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                    size: 22,
                                  ),
                                  onPressed: () => _deleteProduct(product),
                                  tooltip: "Hapus Produk",
                                ),
                              ],
                            ),
                            const SizedBox(width: 6),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          "Tambah Produk",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
