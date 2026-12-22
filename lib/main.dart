import 'package:flutter/material.dart';

void main() {
  runApp(const LokalniVodicApp());
}

class Tour {
  const Tour({
    required this.id,
    required this.title,
    required this.city,
    required this.category,
    required this.description,
    required this.priceEuros,
    required this.durationMinutes,
    required this.freePlaces,
  });

  final String id;
  final String title;
  final String city;
  final String category;
  final String description;
  final int priceEuros;
  final int durationMinutes;
  final int freePlaces;

  Tour copyWith({int? freePlaces}) {
    return Tour(
      id: id,
      title: title,
      city: city,
      category: category,
      description: description,
      priceEuros: priceEuros,
      durationMinutes: durationMinutes,
      freePlaces: freePlaces ?? this.freePlaces,
    );
  }
}

class Booking {
  const Booking({
    required this.tourTitle,
    required this.city,
    required this.numberOfPeople,
    required this.pricePerPerson,
  });

  final String tourTitle;
  final String city;
  final int numberOfPeople;
  final int pricePerPerson;

  int get totalPrice => numberOfPeople * pricePerPerson;
}

const sampleTours = <Tour>[
  Tour(
    id: 'ljubljana-food',
    title: 'Okusi Ljubljane',
    city: 'Ljubljana',
    category: 'Kulinarika',
    description: 'Sprehod po mestu z okušanjem lokalnih jedi.',
    priceEuros: 25,
    durationMinutes: 120,
    freePlaces: 8,
  ),
  Tour(
    id: 'ljubljana-history',
    title: 'Zgodovinsko središče',
    city: 'Ljubljana',
    category: 'Zgodovina',
    description: 'Spoznaj zgodbe in znamenitosti starega mestnega jedra.',
    priceEuros: 18,
    durationMinutes: 90,
    freePlaces: 12,
  ),
  Tour(
    id: 'bohinj-nature',
    title: 'Sprehod ob Bohinjskem jezeru',
    city: 'Bohinj',
    category: 'Narava',
    description: 'Voden sprehod ob jezeru in skozi bližnjo okolico.',
    priceEuros: 30,
    durationMinutes: 150,
    freePlaces: 6,
  ),
];

class LokalniVodicApp extends StatelessWidget {
  const LokalniVodicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LokalniVodič',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
        ),
        useMaterial3: true,
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final List<Tour> _tours = List.of(sampleTours);
  final List<Booking> _bookings = [];

  final List<String> _titles = const [
    'LokalniVodič',
    'Moje rezervacije',
    'Profil',
  ];

  bool _reserve(Tour tour, int numberOfPeople) {
    final index = _tours.indexWhere((item) => item.id == tour.id);

    if (index == -1) return false;

    final currentTour = _tours[index];

    if (numberOfPeople < 1 || numberOfPeople > currentTour.freePlaces) {
      return false;
    }

    setState(() {
      _tours[index] = currentTour.copyWith(
        freePlaces: currentTour.freePlaces - numberOfPeople,
      );

      _bookings.add(
        Booking(
          tourTitle: currentTour.title,
          city: currentTour.city,
          numberOfPeople: numberOfPeople,
          pricePerPerson: currentTour.priceEuros,
        ),
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rezervacija je dodana.')),
    );

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ExplorePage(
        tours: _tours,
        onTourSelected: (tour) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TourDetailsPage(
                tour: tour,
                onReserve: (numberOfPeople) {
                  final reserved = _reserve(tour, numberOfPeople);
                  if (reserved) Navigator.of(context).pop();
                },
              ),
            ),
          );
        },
      ),
      BookingsPage(bookings: _bookings),
      const InfoPage(message: 'Podatki o tvojem profilu bodo prikazani tukaj.'),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Razišči',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_available_outlined),
            selectedIcon: Icon(Icons.event_available),
            label: 'Rezervacije',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class ExplorePage extends StatelessWidget {
  const ExplorePage({
    required this.tours,
    required this.onTourSelected,
    super.key,
  });

  final List<Tour> tours;
  final ValueChanged<Tour> onTourSelected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Doživetja z lokalnimi vodniki',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        const Text('Izberi turo in spoznaj kraj skozi oči domačina.'),
        const SizedBox(height: 20),
        for (final tour in tours)
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.tour_outlined),
              ),
              title: Text(tour.title),
              subtitle: Text(
                '${tour.city} • ${tour.category}\n'
                '${tour.durationMinutes} min • '
                '${tour.freePlaces} prostih mest',
              ),
              isThreeLine: true,
              trailing: Text('${tour.priceEuros} €'),
              onTap: () => onTourSelected(tour),
            ),
          ),
      ],
    );
  }
}

class TourDetailsPage extends StatefulWidget {
  const TourDetailsPage({
    required this.tour,
    required this.onReserve,
    super.key,
  });

  final Tour tour;
  final ValueChanged<int> onReserve;

  @override
  State<TourDetailsPage> createState() => _TourDetailsPageState();
}

class _TourDetailsPageState extends State<TourDetailsPage> {
  int _selectedPeople = 1;

  @override
  Widget build(BuildContext context) {
    final tour = widget.tour;

    return Scaffold(
      appBar: AppBar(title: const Text('Podrobnosti ture')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tour.title,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          Text(tour.description),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: const Text('Kraj'),
            subtitle: Text(tour.city),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Kategorija'),
            subtitle: Text(tour.category),
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Trajanje'),
            subtitle: Text('${tour.durationMinutes} minut'),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Prosta mesta'),
            subtitle: Text('${tour.freePlaces}'),
          ),
          const SizedBox(height: 16),
          if (tour.freePlaces > 0) ...[
            DropdownButtonFormField<int>(
              value: _selectedPeople,
              decoration: const InputDecoration(
                labelText: 'Število oseb',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var people = 1; people <= tour.freePlaces; people++)
                  DropdownMenuItem(
                    value: people,
                    child: Text('$people oseb'),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedPeople = value;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            Text(
              'Skupaj: ${_selectedPeople * tour.priceEuros} €',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => widget.onReserve(_selectedPeople),
              child: const Text('Rezerviraj'),
            ),
          ] else
            const Text('Ta tura je polna.'),
        ],
      ),
    );
  }
}

class BookingsPage extends StatelessWidget {
  const BookingsPage({
    required this.bookings,
    super.key,
  });

  final List<Booking> bookings;

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return const Center(
        child: Text('Tvoje rezervacije bodo prikazane tukaj.'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final booking in bookings)
          Card(
            child: ListTile(
              leading: const Icon(Icons.event_available),
              title: Text(booking.tourTitle),
              subtitle: Text(
                '${booking.city} • ${booking.numberOfPeople} oseb',
              ),
              trailing: Text('${booking.totalPrice} €'),
            ),
          ),
      ],
    );
  }
}

class InfoPage extends StatelessWidget {
  const InfoPage({
    required this.message,
    super.key,
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}