import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/ai_personality.dart';
import 'chat_screen.dart';

class PersonalitySelectionScreen extends StatefulWidget {
  const PersonalitySelectionScreen({super.key});

  @override
  State<PersonalitySelectionScreen> createState() => _PersonalitySelectionScreenState();
}

class _PersonalitySelectionScreenState extends State<PersonalitySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<AIPersonality> filteredPersonalities = [];

  @override
  void initState() {
    super.initState();
    filteredPersonalities = List.from(AIPersonality.personalities);
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredPersonalities = AIPersonality.personalities
          .where((personality) =>
              personality.name.toLowerCase().contains(query) ||
              personality.description.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                'Choose a Category',
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.9,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: filteredPersonalities.length,
                  itemBuilder: (context, index) {
                    final personality = filteredPersonalities[index];
                    return _PersonalityCard(
                      personality: personality,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatScreen(
                              initialPersonality: personality,
                            ),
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
      ),
    );
  }
}

class _PersonalityCard extends StatelessWidget {
  final AIPersonality personality;
  final VoidCallback onTap;

  const _PersonalityCard({
    required this.personality,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Define color variants for different cards
    final Color startColor;
    final Color endColor;
    final Color textColor;

    switch (personality.id) {
      case 'travel_guide':
        startColor = const Color(0xFFFF9A9E);
        endColor = const Color(0xFFFAD0C4);
        textColor = Colors.black87;
        break;
      case 'driving_instructor':
        startColor = const Color(0xFFA1C4FD);
        endColor = const Color(0xFFC2E9FB);
        textColor = Colors.black87;
        break;
      case 'home_chef':
        startColor = const Color(0xFFFFD1FF);
        endColor = const Color(0xFFFAD0C4);
        textColor = Colors.black87;
        break;
      case 'tech_guru':
        startColor = const Color(0xFFA6C1EE);
        endColor = const Color(0xFFFBC2EB);
        textColor = Colors.black87;
        break;
      case 'digital_artist':
        startColor = const Color(0xFFFFDEE9);
        endColor = const Color(0xFFFFE0FE);
        textColor = Colors.black87;
        break;
      default:
        startColor = Colors.blue.shade100;
        endColor = Colors.blue.shade200;
        textColor = Colors.black87;
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [startColor, endColor],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon in a circular container
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    personality.icon,
                    style: const TextStyle(fontSize: 30),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Title
              Text(
                personality.name,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              // Description
              Text(
                personality.description.split(' ').take(4).join(' '),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: textColor.withOpacity(0.8),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              // View button
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  'View',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
