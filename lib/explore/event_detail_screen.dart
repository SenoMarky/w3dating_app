import 'package:flutter/material.dart';
import 'package:w3dating_app/services/event_service.dart';
import 'package:w3dating_app/explore/event_form_screen.dart';
import 'package:intl/intl.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;

  const EventDetailScreen({Key? key, required this.eventId}) : super(key: key);

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  Map<String, dynamic>? _event;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isActionLoading = false;

  @override
  void initState() {
    super.initState();
    _loadEventDetail();
  }

  Future<void> _loadEventDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await EventService.getEventDetail(widget.eventId);

    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        _event = result['data'];
      } else {
        _errorMessage = result['message'] ?? 'Failed to load event';
      }
    });
  }

  Future<void> _handleJoinEvent() async {
    setState(() => _isActionLoading = true);

    final result = await EventService.joinEvent(widget.eventId);

    setState(() => _isActionLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Action completed'),
          backgroundColor: result['success'] == true ? Colors.green : Colors.red,
        ),
      );

      if (result['success'] == true) {
        _loadEventDetail();
      }
    }
  }

  Future<void> _handleUnjoinEvent() async {
    setState(() => _isActionLoading = true);

    final result = await EventService.unjoinEvent(widget.eventId);

    setState(() => _isActionLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Action completed'),
          backgroundColor: result['success'] == true ? Colors.green : Colors.red,
        ),
      );

      if (result['success'] == true) {
        _loadEventDetail();
      }
    }
  }

  Future<void> _handleEditEvent() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EventFormScreen(event: _event),
      ),
    );

    if (result == true) {
      _loadEventDetail();
    }
  }

  Future<void> _handleDeleteEvent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Event'),
        content: const Text('Are you sure you want to delete this event? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isActionLoading = true);

      final result = await EventService.deleteEvent(widget.eventId);

      setState(() => _isActionLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Action completed'),
            backgroundColor: result['success'] == true ? Colors.green : Colors.red,
          ),
        );

        if (result['success'] == true) {
          Navigator.pop(context, true); // Return to explore screen
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadEventDetail,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _event == null
                  ? const Center(child: Text('Event not found'))
                  : CustomScrollView(
                      slivers: [
                        SliverAppBar(
                          expandedHeight: 300,
                          pinned: true,
                          flexibleSpace: FlexibleSpaceBar(
                            background: _event!['image'] != null
                                ? Image.network(
                                    _event!['image'],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        Container(
                                      color: Colors.grey[800],
                                      child: const Center(
                                        child: Icon(Icons.event, size: 80, color: Colors.white54),
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.grey[800],
                                    child: const Center(
                                      child: Icon(Icons.event, size: 80, color: Colors.white54),
                                    ),
                                  ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Title
                                Text(
                                  _event!['title'] ?? 'Untitled Event',
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),

                                // Date & Time
                                _buildInfoRow(
                                  Icons.access_time,
                                  DateFormat('EEEE, MMM dd, yyyy • HH:mm')
                                      .format(DateTime.parse(_event!['datetime'])),
                                ),
                                const SizedBox(height: 12),

                                // Location
                                _buildInfoRow(
                                  Icons.location_on,
                                  _event!['location'] ?? 'No location',
                                ),
                                const SizedBox(height: 12),

                                // Creator
                                _buildInfoRow(
                                  Icons.person,
                                  'Created by ${_event!['creator']['name']}',
                                ),
                                const SizedBox(height: 12),

                                // Participants count
                                _buildInfoRow(
                                  Icons.people,
                                  '${_event!['participants_count']} ${_event!['participants_count'] == 1 ? 'person' : 'people'} joined',
                                ),
                                const SizedBox(height: 24),

                                // Description
                                const Text(
                                  'About Event',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _event!['description'] ?? 'No description',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[300],
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Participants List
                                if (_event!['participants'] != null &&
                                    (_event!['participants'] as List).isNotEmpty) ...[
                                  const Text(
                                    'Participants',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: (_event!['participants'] as List).map((participant) {
                                      return Chip(
                                        avatar: const CircleAvatar(
                                          child: Icon(Icons.person, size: 16),
                                        ),
                                        label: Text(participant['name']),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Action Buttons
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
      bottomSheet: _event == null
          ? null
          : Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              padding: const EdgeInsets.all(16),
              child: SafeArea(
                child: _isActionLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _event!['is_creator'] == true
                        ? Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _handleDeleteEvent,
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  label: const Text('DELETE', style: TextStyle(color: Colors.red)),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    side: const BorderSide(color: Colors.red),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _handleEditEvent,
                                  icon: const Icon(Icons.edit),
                                  label: const Text('EDIT'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _event!['has_joined'] == true
                                  ? _handleUnjoinEvent
                                  : _handleJoinEvent,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _event!['has_joined'] == true
                                    ? Colors.grey[700]
                                    : Colors.blue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                _event!['has_joined'] == true ? 'LEAVE EVENT' : 'JOIN EVENT',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[400]),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[300],
            ),
          ),
        ),
      ],
    );
  }
}
