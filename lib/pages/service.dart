import 'package:material_ui/material_ui.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Main Service Page
class Service extends StatefulWidget {
  const Service({super.key});

  @override
  State<Service> createState() => _ServicePageState();
}

class _ServicePageState extends State<Service> {

  // Reference to "services" in Firebase Realtime Database
  final DatabaseReference serviceRef =
  FirebaseDatabase.instanceFor(
    app: FirebaseDatabase.instance.app,
    databaseURL: 'https://flutter-app-911e8-default-rtdb.firebaseio.com/',
  ).ref().child("services");

  // Predefined icons user can select
  final Map<String, IconData> iconOptions = {
    "Standard": Icons.house_outlined,
    "Deep": Icons.pan_tool_sharp,
    "Detailed": Icons.window_sharp,
    "Eco-friendly": Icons.eco_outlined,
    "Other": Icons.cleaning_services_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // Top AppBar without logout option
      appBar: AppBar(
        title: const Text(
          "Our Services",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,

        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Logout",
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;

              Navigator.pushNamedAndRemoveUntil(
                context,
                '/',
                    (route) => false,
              );
            },
          ),
        ],
      ),

      // Floating button to add a new service
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink[200],
        foregroundColor: Colors.white,
        elevation: 4,
        child: const Icon(Icons.add, size: 30),
        onPressed: () {
          _openServiceForm(context);
        },
      ),

      // Body shows list of services from Firebase
      body: Container(
        color: Colors.pink[50],
        child: StreamBuilder(
          stream: serviceRef.onValue,
          builder: (context, snapshot) {

            // Show error if something goes wrong
            if (snapshot.hasError) {
              return const Center(
                child: Text("Error loading services"),
              );
            }

            // Show loading indicator
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Colors.green,
                ),
              );
            }

            // Show message if no data exists
            if (!snapshot.hasData ||
                snapshot.data?.snapshot.value == null) {
              return const Center(
                child: Text(
                  "No services available",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
              );
            }

            // Convert Firebase snapshot to a list
            final data =
            snapshot.data!.snapshot.value as Map<dynamic, dynamic>;
            final items = data.values.toList();

            // Display list of services
            return ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
              const SizedBox(height: 18),

              itemBuilder: (context, index) {
                final service = items[index];

                // Build a card for each service
                return _serviceCard(
                  service["id"],
                  service["iconName"] ?? "Other",
                  service["title"],
                  service["subtitle"],
                );
              },
            );
          },
        ),
      ),
    );
  }

  // --------------------- SERVICE CARD ---------------------

  // Card for each service with icon, title, subtitle, edit/delete
  Widget _serviceCard(
      String id, String iconName, String title, String subtitle) {

    return Card(
      color: Colors.white,
      elevation: 4,
      shadowColor: Colors.pink[100],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),

        child: Row(
          children: [

            // Display service icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.pink[50],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                iconOptions[iconName] ??
                    Icons.miscellaneous_services,
                size: 32,
                color: Colors.green[700],
              ),
            ),

            const SizedBox(width: 15),

            // Service title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // Edit and Delete buttons
            Column(
              children: [

                IconButton(
                  icon: Icon(
                    Icons.edit,
                    color: Colors.green[700],
                  ),
                  onPressed: () {
                    _openServiceForm(
                      context,
                      id: id,
                      title: title,
                      subtitle: subtitle,
                      iconName: iconName,
                    );
                  },
                ),

                IconButton(
                  icon: const Icon(
                    Icons.delete,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _deleteService(id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --------------------- CREATE + UPDATE FORM ---------------------

  void _openServiceForm(
      BuildContext context, {
        String? id,
        String? title,
        String? subtitle,
        String? iconName,
      }) {

    // Controllers to get input text
    final titleController = TextEditingController(text: title);
    final subtitleController = TextEditingController(text: subtitle);

    String selectedIconName = iconName ?? iconOptions.keys.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(

          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          // Form title
          title: Text(
            id == null ? "Add Service" : "Edit Service",
            style: TextStyle(
              color: Colors.green[700],
              fontWeight: FontWeight.bold,
            ),
          ),

          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                // Title input
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: "Title",
                    prefixIcon: const Icon(Icons.cleaning_services),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.green[700]!,
                        width: 2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Subtitle input
                TextField(
                  controller: subtitleController,
                  decoration: InputDecoration(
                    labelText: "Subtitle",
                    prefixIcon: const Icon(Icons.description),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.green[700]!,
                        width: 2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // Dropdown to select icon
                DropdownButtonFormField<String>(
                  initialValue: selectedIconName,
                  decoration: InputDecoration(
                    labelText: "Select Icon",
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  items: iconOptions.keys
                      .map((name) => DropdownMenuItem(
                    value: name,
                    child: Row(
                      children: [
                        Icon(
                          iconOptions[name],
                          color: Colors.green[700],
                        ),
                        const SizedBox(width: 10),
                        Text(name),
                      ],
                    ),
                  ))
                      .toList(),

                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        selectedIconName = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          // Form buttons
          actions: [

            // Cancel button
            TextButton(
              child: const Text(
                "Cancel",
                style: TextStyle(color: Colors.grey),
              ),
              onPressed: () => Navigator.pop(context),
            ),

            // Add or Update button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              onPressed: () {
                final sid = id ??
                    DateTime.now().millisecondsSinceEpoch.toString();

                final serviceData = {
                  "id": sid,
                  "title": titleController.text,
                  "subtitle": subtitleController.text,
                  "iconName": selectedIconName,
                };

                // Save to Firebase
                serviceRef.child(sid).set(serviceData);

                Navigator.pop(context);
              },

              child: Text(id == null ? "Add" : "Update"),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------- DELETE SERVICE ---------------------

  void _deleteService(String id) async {
    await serviceRef.child(id).remove();
  }
}
