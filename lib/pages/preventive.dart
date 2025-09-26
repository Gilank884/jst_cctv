import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PreventivePage extends StatefulWidget {
  const PreventivePage({super.key});

  @override
  State<PreventivePage> createState() => _PreventivePageState();
}

class _PreventivePageState extends State<PreventivePage>
    with SingleTickerProviderStateMixin {
  final supabase = Supabase.instance.client;

  late Future<List<Map<String, dynamic>>> ticketsFuture;

  @override
  void initState() {
    super.initState();
    ticketsFuture = _fetchTickets();
  }

  // Ambil hanya tiket dengan jenis PM
  Future<List<Map<String, dynamic>>> _fetchTickets() async {
    final response = await supabase
        .from('tickets')
        .select()
        .eq('jenis', 'PM'); // filter langsung di query Supabase

    return (response as List).map((e) => e as Map<String, dynamic>).toList();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Tickets"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "OPEN"),
              Tab(text: "CLOSE"),
            ],
          ),
        ),
        body: FutureBuilder<List<Map<String, dynamic>>>(
          future: ticketsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text("Tidak ada tiket"));
            }

            final tickets = snapshot.data!;

            return TabBarView(
              children: [
                _buildTicketList(tickets, "OPEN"),
                _buildTicketList(tickets, "CLOSE"),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTicketList(List<Map<String, dynamic>> allTickets, String status) {
    // filter tiket berdasarkan status + jenis PM
    final filtered = allTickets.where(
      (t) => t["status"] == status && t["jenis"] == "PM",
    );

    if (filtered.isEmpty) {
      return const Center(child: Text("Tidak ada tiket"));
    }

    return ListView(
      children: filtered.map((t) {
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: ListTile(
            title: Text(t["lokasi"] ?? ""),
            subtitle: Text("Jenis: ${t["jenis"] ?? '-'}"),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: t["status"] == "OPEN" ? Colors.green : Colors.grey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                t["status"],
                style: const TextStyle(color: Colors.white),
              ),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TicketDetailPage(ticket: t),
                ),
              ).then((_) {
                // Refresh list setelah kembali dari detail
                setState(() {
                  ticketsFuture = _fetchTickets();
                });
              });
            },
          ),
        );
      }).toList(),
    );
  }
}

// ----------------- DETAIL PAGE -----------------
class TicketDetailPage extends StatefulWidget {
  final Map<String, dynamic> ticket;

  const TicketDetailPage({super.key, required this.ticket});

  @override
  State<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends State<TicketDetailPage> {
  final supabase = Supabase.instance.client;

  late TextEditingController lokasiController;
  late String status;

  @override
  void initState() {
    super.initState();
    lokasiController = TextEditingController(text: widget.ticket["lokasi"] ?? "");
    status = widget.ticket["status"] ?? "OPEN";
  }

  Future<void> _updateTicket() async {
    try {
      await supabase.from("tickets").update({
        "lokasi": lokasiController.text,
        "status": status,
      }).eq("id", widget.ticket["id"]); // pastikan ada kolom id di tabel

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tiket berhasil diupdate")),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Detail Tiket"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("ID: ${widget.ticket["id"]}"),
            const SizedBox(height: 12),
            TextField(
              controller: lokasiController,
              decoration: const InputDecoration(labelText: "Lokasi"),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(value: "OPEN", child: Text("OPEN")),
                DropdownMenuItem(value: "CLOSE", child: Text("CLOSE")),
              ],
              onChanged: (val) => setState(() => status = val ?? "OPEN"),
              decoration: const InputDecoration(labelText: "Status"),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _updateTicket,
                child: const Text("Update"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
