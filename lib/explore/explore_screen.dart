import 'package:flutter/material.dart';
import 'package:w3dating_app/template/sidebar.dart';
import 'package:w3dating_app/services/event_service.dart';
import 'package:w3dating_app/explore/event_form_screen.dart';
import 'package:w3dating_app/explore/event_detail_screen.dart';
import 'package:intl/intl.dart';

class ExploreScreen extends StatefulWidget {
	const ExploreScreen({Key? key}) : super(key: key);

	@override
	State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
	final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
	List<dynamic> _events = [];
	bool _isLoading = true;
	String? _errorMessage;

	@override
	void initState() {
		super.initState();
		_loadEvents();
	}

	Future<void> _loadEvents() async {
		setState(() {
			_isLoading = true;
			_errorMessage = null;
		});

		final result = await EventService.getAllEvents(upcomingOnly: true);
		
		setState(() {
			_isLoading = false;
			if (result['success'] == true) {
				_events = result['data'] ?? [];
			} else {
				_errorMessage = result['message'] ?? 'Failed to load events';
			}
		});
	}

	void _navigateToCreateEvent() async {
		final result = await Navigator.push(
			context,
			MaterialPageRoute(builder: (context) => const EventFormScreen()),
		);
		
		if (result == true) {
			_loadEvents();
		}
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			key: _scaffoldKey,
			backgroundColor: Theme.of(context).scaffoldBackgroundColor,
			drawer: const SideBar(),
			appBar: AppBar(
				backgroundColor: Colors.transparent,
				elevation: 0,
				leading: IconButton(
					icon: const Icon(Icons.menu),
					onPressed: () => _scaffoldKey.currentState?.openDrawer(),
				),
				centerTitle: true,
				title: const Text('Explore Events', style: TextStyle(fontWeight: FontWeight.w600)),
				actions: [
					IconButton(
						icon: const Icon(Icons.add_circle_outline),
						onPressed: _navigateToCreateEvent,
					),
				],
			),
			body: SafeArea(
				child: _isLoading
					? const Center(child: CircularProgressIndicator())
					: _errorMessage != null
						? Center(
							child: Column(
								mainAxisAlignment: MainAxisAlignment.center,
								children: [
									Text(_errorMessage!, style: const TextStyle(color: Colors.red)),
									const SizedBox(height: 16),
									ElevatedButton(
										onPressed: _loadEvents,
										child: const Text('Retry'),
									),
								],
							),
						)
						: RefreshIndicator(
							onRefresh: _loadEvents,
							child: _events.isEmpty
								? ListView(
									children: [
										const SizedBox(height: 100),
										const Center(
											child: Column(
												children: [
													Icon(Icons.event_busy, size: 80, color: Colors.grey),
													SizedBox(height: 16),
													Text('No events available', style: TextStyle(fontSize: 18, color: Colors.grey)),
													SizedBox(height: 8),
													Text('Create your first event!', style: TextStyle(color: Colors.grey)),
												],
											),
										),
									],
								)
								: ListView.builder(
									padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
									itemCount: _events.length,
									itemBuilder: (context, index) {
										final event = _events[index];
										return Padding(
											padding: const EdgeInsets.only(bottom: 20.0),
											child: _ExploreCard(
												event: event,
												onTap: () async {
													final result = await Navigator.push(
														context,
														MaterialPageRoute(
															builder: (context) => EventDetailScreen(eventId: event['id']),
														),
													);
													if (result == true) {
														_loadEvents();
													}
												},
												onRefresh: _loadEvents,
											),
										);
									},
								),
						),
			),
		);
	}
}

class _ExploreCard extends StatelessWidget {
	final Map<String, dynamic> event;
	final VoidCallback onTap;
	final VoidCallback onRefresh;

	const _ExploreCard({
		Key? key,
		required this.event,
		required this.onTap,
		required this.onRefresh,
	}) : super(key: key);

	@override
	Widget build(BuildContext context) {
		final DateTime eventDate = DateTime.parse(event['datetime']);
		final String formattedDate = DateFormat('MMM dd, yyyy • HH:mm').format(eventDate);
		final bool isCreator = event['is_creator'] ?? false;
		final bool hasJoined = event['has_joined'] ?? false;
		final int participantsCount = event['participants_count'] ?? 0;

		return GestureDetector(
			onTap: onTap,
			child: AspectRatio(
				aspectRatio: 16 / 11,
				child: ClipRRect(
					borderRadius: BorderRadius.circular(16),
					child: Stack(
						fit: StackFit.expand,
						children: [
							event['image'] != null
								? Image.network(
									event['image'],
									fit: BoxFit.cover,
									loadingBuilder: (context, child, progress) {
										if (progress == null) return child;
										return Container(color: Colors.grey[900], child: const Center(child: CircularProgressIndicator()));
									},
									errorBuilder: (context, err, st) => Container(
										color: Colors.grey[800],
										child: const Center(child: Icon(Icons.event, size: 60, color: Colors.white54)),
									),
								)
								: Container(
									color: Colors.grey[800],
									child: const Center(child: Icon(Icons.event, size: 60, color: Colors.white54)),
								),
							Container(
								decoration: BoxDecoration(
									gradient: LinearGradient(
										begin: Alignment.topCenter,
										end: Alignment.bottomCenter,
									colors: [Colors.transparent, Colors.black.withValues(alpha: 0.8)],
									),
								),
							),
							Positioned(
								top: 12,
								right: 12,
								child: Container(
									padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
									decoration: BoxDecoration(
										color: Colors.black.withValues(alpha: 0.6),
										borderRadius: BorderRadius.circular(20),
									),
									child: Row(
										mainAxisSize: MainAxisSize.min,
										children: [
											const Icon(Icons.people, size: 16, color: Colors.white),
											const SizedBox(width: 4),
											Text(
												'$participantsCount',
												style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
											),
										],
									),
								),
							),
							if (isCreator)
								Positioned(
									top: 12,
									left: 12,
									child: Container(
										padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
										decoration: BoxDecoration(
											color: Colors.blue.withValues(alpha: 0.9),
											borderRadius: BorderRadius.circular(20),
										),
										child: const Text(
											'Your Event',
											style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
										),
									),
								),
							Padding(
								padding: const EdgeInsets.all(20.0),
								child: Column(
									mainAxisAlignment: MainAxisAlignment.end,
									crossAxisAlignment: CrossAxisAlignment.start,
									children: [
										Text(
											event['title'] ?? 'Untitled Event',
											style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
											maxLines: 2,
											overflow: TextOverflow.ellipsis,
										),
										const SizedBox(height: 6),
										Row(
											children: [
												const Icon(Icons.access_time, size: 14, color: Colors.white70),
												const SizedBox(width: 4),
												Expanded(
													child: Text(
														formattedDate,
														style: const TextStyle(color: Colors.white70, fontSize: 13),
													),
												),
											],
										),
										const SizedBox(height: 4),
										Row(
											children: [
												const Icon(Icons.location_on, size: 14, color: Colors.white70),
												const SizedBox(width: 4),
												Expanded(
													child: Text(
														event['location'] ?? 'No location',
														style: const TextStyle(color: Colors.white70, fontSize: 13),
														maxLines: 1,
														overflow: TextOverflow.ellipsis,
													),
												),
											],
										),
										const SizedBox(height: 12),
										SizedBox(
											width: 140,
											height: 44,
											child: ElevatedButton(
												style: ElevatedButton.styleFrom(
													backgroundColor: isCreator
														? Colors.orange
														: hasJoined
															? Colors.grey[700]
															: Colors.white,
													foregroundColor: isCreator || hasJoined ? Colors.white : Colors.black,
													shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
													elevation: 6,
													padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
												),
												onPressed: () => onTap(),
												child: Text(
													isCreator ? 'MANAGE' : hasJoined ? 'JOINED' : 'JOIN NOW',
													style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, letterSpacing: 0.6),
												),
											),
										)
									],
								),
							),
						],
					),
				),
			),
		);
	}
}
