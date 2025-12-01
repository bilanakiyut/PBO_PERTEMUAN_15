import 'package:flutter/material.dart';
import '../models/matakuliah.dart';
import '../models/mahasiswa.dart';
import '../database_helper.dart';

class MataKuliahDetailPage extends StatefulWidget {
  const MataKuliahDetailPage({super.key});

  @override
  State<MataKuliahDetailPage> createState() => _MataKuliahDetailPageState();
}

class _MataKuliahDetailPageState extends State<MataKuliahDetailPage> {
  late MataKuliah _matkul;
  late Future<List<Mahasiswa>> _mahasiswaFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _matkul = ModalRoute.of(context)!.settings.arguments as MataKuliah;
    _mahasiswaFuture = _matkul.daftarMahasiswa;
  }

  void _refresh() {
    setState(() {
      _mahasiswaFuture = _matkul.daftarMahasiswa;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_matkul.getNamaMatkul()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Informasi Mata Kuliah ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dosen: ${_matkul.getDosen()}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    Text(
                      'SKS: ${_matkul.getSks()}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- Judul Daftar Mahasiswa + Tombol Tambah ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Mahasiswa',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.indigo),
                  onPressed: () async {
                    final result = await Navigator.pushNamed(
                      context,
                      '/add-mahasiswa',
                      arguments: _matkul,
                    );
                    if (result == true) _refresh();
                  },
                ),
              ],
            ),

            const Divider(),

            // --- List Mahasiswa ---
            Expanded(
              child: FutureBuilder<List<Mahasiswa>>(
                future: _mahasiswaFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text('Belum ada mahasiswa'),
                    );
                  }

                  final data = snapshot.data!;

                  return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (context, i) {
                      final mhs = data[i];

                      return ListTile(
                        title: Text(mhs.nama),
                        subtitle: Text(
                          'NIM: ${mhs.nim} • Semester ${mhs.semester}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Edit Button
                            IconButton(
                              icon:
                                  const Icon(Icons.edit, color: Colors.orange),
                              onPressed: () async {
                                final result = await Navigator.pushNamed(
                                  context,
                                  '/edit-mahasiswa',
                                  arguments: {
                                    'matkul': _matkul,
                                    'mahasiswa': mhs,
                                  },
                                );
                                if (result == true) _refresh();
                              },
                            ),

                            // Delete Button
                            IconButton(
                              icon:
                                  const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await DatabaseHelper.instance
                                    .deleteMahasiswa(mhs.id!);
                                _refresh();
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
