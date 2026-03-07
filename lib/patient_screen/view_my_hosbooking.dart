import 'dart:convert';
import 'package:femitime_project/patient_screen/feeback_hospage.dart';
import 'package:femitime_project/patient_screen/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class HosDoctorAppointmentsPages extends StatefulWidget {
  final int userId;
  const HosDoctorAppointmentsPages({super.key, required this.userId});

  @override
  State<HosDoctorAppointmentsPages> createState() =>
      _HosDoctorAppointmentsPagesState();
}

class _HosDoctorAppointmentsPagesState
    extends State<HosDoctorAppointmentsPages> {
  List<dynamic> bookings = [];
  bool isLoading = true;
  String? errorText;
  int? userId;

  @override
  void initState() {
    super.initState();
    userId = widget.userId;
    fetchBookings();
  }

  String formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    return DateFormat('dd-MM-yyyy').format(date);
  }

  Future<void> checkFeedback(int bookingId, int index) async {
    final url = Uri.parse(
      'https://j55gvxtx-8004.inc1.devtunnels.ms/userapp/booking/$bookingId/feedback/',
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data.isNotEmpty) {
          // Feedback already exists
          bookings[index]['feedback'] = data[0];
        } else {
          bookings[index]['feedback'] = null;
        }

        setState(() {});
      }
    } catch (e) {
      print("Feedback check error: $e");
    }
  }

  Future<void> fetchBookings() async {
  setState(() {
    isLoading = true;
    errorText = null;
    bookings.clear();
  });

  final url = Uri.parse(
    'https://j55gvxtx-8004.inc1.devtunnels.ms/userapp/user/${widget.userId}/hospital/bookings/',
  );

  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final hospitalBookings = jsonDecode(response.body) as List<dynamic>;

      setState(() {
        bookings = hospitalBookings;   // ✅ directly use backend data
        isLoading = false;
      });

      // Check feedback for each booking
      for (int i = 0; i < bookings.length; i++) {
        checkFeedback(bookings[i]['id'], i);
      }
    } else {
      setState(() {
        errorText = 'Failed to load bookings';
        isLoading = false;
      });
    }
  } catch (e) {
    setState(() {
      errorText = 'Error: $e';
      isLoading = false;
    });
  }
}


  Future<void> cancelAppointment(int index) async {

    final bookingId = bookings[index]['id'];

    final url = Uri.parse(
      'https://j55gvxtx-8004.inc1.devtunnels.ms/userapp/user/cancel-booking/$bookingId/$userId/',
    );

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": "cancelled_by_user"}),
      );

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        if (data['status'] == "success") {

          // 🔥 IMPORTANT FIX
          setState(() {
            bookings[index]['status'] = "cancelled_by_user";
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content: Text("Appointment Cancelled Successfully"),
            ),
          );
        }

      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to cancel appointment")),
        );
      }

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => HomeScreen(userId: userId!)),
            );
          },
        ),
        title: const Text('My Appointments'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        // actions: [

        // ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorText != null
          ? Center(child: Text(errorText!))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final appoint = bookings[index];
                final bool isCancelled =
                    appoint['status'] == "cancelled_by_user";

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Doctor name
                        Row(
                          children: [
                            Text(
                              "${(index + 1).toString().padLeft(2, '0')}. ",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 17,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                 "Dr. ${appoint['doctor_name'] ?? 'Unknown'}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                         "Hospital Name:- ${appoint['hospital_name'] ?? 'Unknown'}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 17,
                          ),
                        ),
                        //const SizedBox(width: 18),
                        const SizedBox(height: 10),
                        // Date & Time
                          Text(
                            " Place:- ${appoint['place'] ?? 'Unknown'}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 17,
                              ),
                            ),
                            const SizedBox(height: 15),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today,
                              size: 18,
                              color: Color(0xFF06857B),
                            ),
                            const SizedBox(width: 6),
                            Text(formatDate(appoint['date'])),
                            const SizedBox(width: 18),
                            const Icon(
                              Icons.access_time_filled,
                              size: 18,
                              color: Color(0xFF06857B),
                            ),
                            const SizedBox(width: 6),
                            Text(appoint['time'] ?? ''),
                          ],
                        ),

                        const SizedBox(height: 14),
                      Row(
  crossAxisAlignment: CrossAxisAlignment.center,
  children: [

    /// LEFT SIDE (Feedback Section)
    Expanded(
      child: appoint['feedback'] == null
          ? ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF06857B),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HosFeedbackPage(
                      userid: userId,
                      doctorId: appoint['doctor_id'],
                      bookingId: appoint['id'],
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.rate_review, size: 18,color: Colors.white),
              label:  Text(
                "Give Feedback",
                style: TextStyle(fontWeight: FontWeight.w600,
                color: Colors.white),
              ),
            )
          : Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        appoint['feedback']['rating'].toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appoint['feedback']['comments'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
    ),

    const SizedBox(width: 12),

    /// RIGHT SIDE (Cancel Section)
    isCancelled
        ? Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.red),
            ),
            child: const Text(
              "Cancelled",
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 8),
            ),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text('Cancel Appointment'),
                  content: const Text(
                    'Are you sure you want to cancel this appointment?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('No'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await cancelAppointment(index);
                      },
                      child: const Text(
                        'Yes, Cancel',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            child: const Text(
              "Cancel",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
  ],
),

                        // Align(
                        //   alignment: AlignmentGeometry.centerLeft,
                        //   child: ElevatedButton(
                        //     onPressed: () {},
                        //     child: Text('Feedback'),
                        //   ),
                        // ),
                        // Cancel status / Button
                        // Align(
                        //   alignment: Alignment.centerRight,
                        //   child: isCancelled
                        //       ? const Text(
                        //           'Cancelled Appointment',
                        //           style: TextStyle(
                        //             color: Colors.red,
                        //             fontWeight: FontWeight.w600,
                        //           ),
                        //         )
                        //       : TextButton(
                        //           onPressed: () {
                        //             showDialog(
                        //               context: context,
                        //               builder: (_) => AlertDialog(
                        //                 title: const Text('Cancel Appointment'),
                        //                 content: const Text(
                        //                   'Are you sure you want to cancel this appointment?',
                        //                 ),
                        //                 actions: [
                        //                   TextButton(
                        //                     onPressed: () =>
                        //                         Navigator.pop(context),
                        //                     child: const Text('No'),
                        //                   ),
                        //                   TextButton(
                        //                     onPressed: () {
                        //                       Navigator.pop(context);
                        //                       cancelAppointment(index);
                        //                     },
                        //                     child: const Text(
                        //                       'Yes, Cancel',
                        //                       style: TextStyle(
                        //                         color: Colors.red,
                        //                       ),
                        //                     ),
                        //                   ),
                        //                 ],
                        //               ),
                        //             );
                        //           },
                        //           child: const Text(
                        //             'Cancel',
                        //             style: TextStyle(color: Colors.red),
                        //           ),
                        //         ),
                        // ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
