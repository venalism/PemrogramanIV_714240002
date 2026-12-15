import 'dart:async';

import 'package:dio/dio.dart';

import '../../services/auth_manager.dart';
import 'login_page.dart';

import 'package:flutter/material.dart';

import '../../model/contact_model.dart';
import '../../services/api_services.dart';
import '../widget/contact_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.session});
  final AuthManager session;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final api = ApiServices();
  final form = GlobalKey<FormState>();
  final name = TextEditingController();
  final phone = TextEditingController();
  List<ContactsModel>? contacts;
  ContactResponse? response;
  String? editingId;
  bool busy = false;

  late final Timer expiry;
  bool leaving = false;

  @override
  void initState() {
    super.initState();
    expiry = Timer(widget.session.expiresAt.difference(DateTime.now()), logout);
  }

  Future<void> logout() async {
    if (leaving) return;
    leaving = true;
    try {
      await AuthManager.logout();
    } finally {
      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginPage()),
          (_) => false,
        );
      }
    }
  }

  Future<void> confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Anda yakin ingin logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) await logout();
  }

  @override
  void dispose() {
    expiry.cancel();
    scroll.dispose();
    api.dio.close(force: true);
    name.dispose();
    phone.dispose();
    super.dispose();
  }

  Future<void> runRequest(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (error) {
      if (!mounted) return;
      final body = error is DioException ? error.response?.data : null;
      final message = body is Map ? body['message'] : null;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            message is String
                ? message
                : 'Permintaan gagal. Periksa koneksi lalu coba lagi.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> refresh() async {
    final list = await api.getAllContact();
    if (mounted) setState(() => contacts = list.reversed.toList());
  }

  void clearForm() {
    form.currentState?.reset();
    editingId = null;
    name.clear();
    phone.clear();
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    await runRequest(() async {
      final input = ContactInput(
        namaKontak: name.text.trim(),
        nomorHp: phone.text.trim(),
      );
      final result = editingId == null
          ? await api.postContact(input)
          : await api.putContact(editingId!, input);
      if (!mounted) return;
      setState(() {
        response = result;
        clearForm();
      });
      await refresh();
    });
  }

  Future<void> edit(String id) => runRequest(() async {
    final contact = await api.getSingleContact(id);
    if (!mounted) return;
    setState(() {
      clearForm();
      editingId = contact.id;
      name.text = contact.namaKontak;
      phone.text = contact.nomorHp;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  });

  final scroll = ScrollController();

  Future<void> remove(ContactsModel contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus kontak ${contact.namaKontak}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await runRequest(() async {
      final result = await api.deleteContact(contact.id);
      if (!mounted) return;
      setState(() {
        response = result;
        if (editingId == contact.id) clearForm();
      });
      await refresh();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Contacts API'),
      actions: [
        IconButton(
          onPressed: busy ? null : confirmLogout,
          tooltip: 'Logout',
          icon: const Icon(Icons.logout),
        ),
      ],
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: CustomScrollView(
          controller: scroll,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Form(
                  key: form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        margin: EdgeInsets.zero,
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.account_circle_rounded),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Login sebagai ${widget.session.username}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Token',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                widget.session.token,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: name,
                        readOnly: busy,
                        decoration: const InputDecoration(
                          labelText: 'Nama',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => (value ?? '').trim().length < 4
                            ? 'Masukkan minimal 4 karakter'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: phone,
                        readOnly: busy,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Nomor HP',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            RegExp(r'^[0-9]+$').hasMatch((value ?? '').trim())
                            ? null
                            : 'Nomor HP harus berisi angka',
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: busy ? null : save,
                            child: Text(editingId == null ? 'POST' : 'UPDATE'),
                          ),
                          if (editingId != null)
                            OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () => setState(clearForm),
                              child: const Text('Cancel Update'),
                            ),
                        ],
                      ),
                      if (response != null)
                        ContactCard(
                          response: response!,
                          onDismissed: () => setState(() => response = null),
                        ),
                      const Divider(height: 32),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton(
                            onPressed: busy ? null : () => runRequest(refresh),
                            child: const Text('Refresh Data'),
                          ),
                          TextButton(
                            onPressed: busy
                                ? null
                                : () => setState(() {
                                    clearForm();
                                    contacts = null;
                                    response = null;
                                  }),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Daftar kontak',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (busy) const LinearProgressIndicator(),
                      if (contacts == null)
                        const Text('Tekan Refresh Data untuk memuat kontak.')
                      else if (contacts!.isEmpty)
                        const Text('Belum ada kontak.'),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverList.builder(
                itemCount: contacts?.length ?? 0,
                itemBuilder: (_, index) {
                  final contact = contacts![index];
                  return Card(
                    child: ListTile(
                      title: Text(contact.namaKontak),
                      subtitle: Text(contact.nomorHp),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit',
                            onPressed: busy ? null : () => edit(contact.id),
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            tooltip: 'Hapus',
                            onPressed: busy ? null : () => remove(contact),
                            icon: const Icon(Icons.delete),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
