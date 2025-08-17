import 'dart:collection';

import 'package:cairo_metro/models/route_details.dart';
import 'package:cairo_metro/models/station.dart';
import 'package:geocoding/geocoding.dart';

import 'package:geolocator/geolocator.dart';

class MetroService {
  final Map<String, List<String>> graph;
  final List<String> line1;
  final List<String> line2;
  final List<String> line3;
  final List<String> line4;

  factory MetroService() => MetroService.cairo();

  MetroService._({
    required this.graph,
    required this.line1,
    required this.line2,
    required this.line3,
    required this.line4,
  });

  factory MetroService.cairo() {
    final Map<String, List<String>> graph = {
      'Helwan': ['Ain Helwan'],
      'Ain Helwan': ['Helwan', 'Helwan University'],
      'Helwan University': ['Ain Helwan', 'Wadi Hof'],
      'Wadi Hof': ['Helwan University', 'Hadayek Helwan'],
      'Hadayek Helwan': ['Wadi Hof', 'El-Maasara'],
      'El-Maasara': ['Hadayek Helwan', 'Tora El-Asmant'],
      'Tora El-Asmant': ['El-Maasara', 'Kozzika'],
      'Kozzika': ['Tora El-Asmant', 'Tora El-Balad'],
      'Tora El-Balad': ['Kozzika', 'Thakanat El-Maadi'],
      'Thakanat El-Maadi': ['Tora El-Balad', 'Maadi'],
      'Maadi': ['Thakanat El-Maadi', 'Hadayek El-Maadi'],
      'Hadayek El-Maadi': ['Maadi', 'Dar El-Salam'],
      'Dar El-Salam': ['Hadayek El-Maadi', 'El-Zahraa'],
      'El-Zahraa': ['Dar El-Salam', 'Mar Girgis'],
      'Mar Girgis': ['El-Zahraa', 'El-Malek El-Saleh'],
      'El-Malek El-Saleh': ['Mar Girgis', 'Al-Sayeda Zeinab'],
      'Al-Sayeda Zeinab': ['El-Malek El-Saleh', 'Saad Zaghloul'],
      'Saad Zaghloul': ['Al-Sayeda Zeinab', 'Sadat'],
      'Gamal Abdel Nasser': ['Sadat', 'Orabi', 'Maspero', 'Attaba'],
      'Orabi': ['Gamal Abdel Nasser', 'Al-Shohadaa'],
      'Al-Shohadaa': ['Orabi', 'Ghamra', 'Masarra', 'Attaba'],
      'Sadat': [
        'Saad Zaghloul',
        'Gamal Abdel Nasser',
        'Mohamed Naguib',
        'Opera',
      ],
      'Attaba': [
        'Mohamed Naguib',
        'Al-Shohadaa',
        'Bab El Shariaa',
        'Gamal Abdel Nasser',
      ],
      'Ghamra': ['Al-Shohadaa', 'El-Demerdash'],
      'El-Demerdash': ['Ghamra', 'Manshiet El-Sadr'],
      'Manshiet El-Sadr': ['El-Demerdash', 'Kobri El-Qobba'],
      'Kobri El-Qobba': ['Manshiet El-Sadr', 'Hammamat El-Qobba'],
      'Hammamat El-Qobba': ['Kobri El-Qobba', 'Saray El-Qobba'],
      'Saray El-Qobba': ['Hammamat El-Qobba', 'Hadayeq El-Zaitoun'],
      'Hadayeq El-Zaitoun': ['Saray El-Qobba', 'Helmeyet El-Zaitoun'],
      'Helmeyet El-Zaitoun': ['Hadayeq El-Zaitoun', 'El-Matareyya'],
      'El-Matareyya': ['Helmeyet El-Zaitoun', 'Ain Shams'],
      'Ain Shams': ['El-Matareyya', 'Ezbet El-Nakhl'],
      'Ezbet El-Nakhl': ['Ain Shams', 'El-Marg'],
      'El-Marg': ['Ezbet El-Nakhl', 'New El-Marg'],
      'New El-Marg': ['El-Marg'],
      'Shubra El-Kheima': ['Kolleyyet El-Zeraa'],
      'Kolleyyet El-Zeraa': ['Shubra El-Kheima', 'Mezallat'],
      'Mezallat': ['Kolleyyet El-Zeraa', 'Khalafawy'],
      'Khalafawy': ['Mezallat', 'St. Teresa'],
      'St. Teresa': ['Khalafawy', 'Rod El-Farag'],
      'Rod El-Farag': ['St. Teresa', 'Masarra'],
      'Masarra': ['Rod El-Farag', 'Al-Shohadaa'],
      'Mohamed Naguib': ['Sadat', 'Attaba'],
      'Cairo University': ['Faisal', 'El Bohoth', 'Boulak El Dakrour'],
      'El Bohoth': ['Cairo University', 'Dokki'],
      'Dokki': ['El Bohoth', 'Opera'],
      'Opera': ['Dokki', 'Sadat'],
      'Faisal': ['Giza', 'Cairo University'],
      'Giza': ['Faisal', 'Omm El-Masryeen'],
      'Omm El-Masryeen': ['Giza', 'Sakiat Mekky'],
      'Sakiat Mekky': ['Omm El-Masryeen', 'El-Mounib'],
      'El-Mounib': ['Sakiat Mekky'],
      'Adly Mansour': ['Haykstep'],
      'Haykstep': ['Adly Mansour', 'Omar Ibn El-Khatab'],
      'Omar Ibn El-Khatab': ['Haykstep', 'Qubaa'],
      'Qubaa': ['Omar Ibn El-Khatab', 'Hisham Barakat'],
      'Hisham Barakat': ['Qubaa', 'Nozha'],
      'Nozha': ['Hisham Barakat', 'Nady El-Shams'],
      'Nady El-Shams': ['Nozha', 'Alf Maskan'],
      'Alf Maskan': ['Nady El-Shams', 'Heliopolis'],
      'Heliopolis': ['Alf Maskan', 'Haroun'],
      'Haroun': ['Heliopolis', 'Al-Ahram'],
      'Al-Ahram': ['Haroun', 'Kolleyet El Banat'],
      'Kolleyet El Banat': ['Al-Ahram', 'Stadium'],
      'Stadium': ['Kolleyet El Banat', 'Fair Zone'],
      'Fair Zone': ['Stadium', 'Abbasia'],
      'Abbasia': ['Fair Zone', 'Abdo Pasha'],
      'Abdo Pasha': ['Abbasia', 'El-Geish'],
      'El-Geish': ['Abdo Pasha', 'Bab El Shariaa'],
      'Bab El Shariaa': ['El-Geish', 'Attaba'],
      'Maspero': ['Gamal Abdel Nasser', 'Safaa Hegazy'],
      'Safaa Hegazy': ['Maspero', 'Kit Kat'],
      'Kit Kat': ['Safaa Hegazy', 'Sudan', 'El-Tawfikia'],
      'Sudan': ['Kit Kat', 'Imbaba'],
      'Imbaba': ['Sudan', 'El-Bohy'],
      'El-Bohy': ['Imbaba', 'Al Qawmeyya'],
      'Al Qawmeyya': ['El-Bohy', 'Ring Road'],
      'Ring Road': ['Al Qawmeyya', 'Rod El-Farag Corridor'],
      'Rod El-Farag Corridor': ['Ring Road'],
      'El-Tawfikia': ['Kit Kat', 'Wadi El Nile'],
      'Wadi El Nile': ['El-Tawfikia', 'Gamaet El-Dowal'],
      'Gamaet El-Dowal': ['Wadi El Nile', 'Boulak El Dakrour'],
      'Boulak El Dakrour': ['Gamaet El-Dowal', 'Cairo University'],
    };

    final List<String> line1 = [
      'Helwan',
      'Ain Helwan',
      'Helwan University',
      'Wadi Hof',
      'Hadayek Helwan',
      'El-Maasara',
      'Tora El-Asmant',
      'Kozzika',
      'Tora El-Balad',
      'Thakanat El-Maadi',
      'Maadi',
      'Hadayeq El-Maadi',
      'Dar El-Salam',
      'El-Zahraa',
      'Mar Girgis',
      'El-Malek El-Saleh',
      'Al-Sayeda Zeinab',
      'Saad Zaghloul',
      'Sadat',
      'Gamal Abdel Nasser',
      'Orabi',
      'Al-Shohadaa',
      'Ghamra',
      'El-Demerdash',
      'Manshiet El-Sadr',
      'Kobri El-Qobba',
      'Hammamat El-Qobba',
      'Saray El-Qobba',
      'Hadayeq El-Zaitoun',
      'Helmeyet El-Zaitoun',
      'El-Matareyya',
      'Ain Shams',
      'Ezbet El-Nakhl',
      'El-Marg',
      'New El-Marg',
    ];

    final List<String> line2 = [
      'El-Mounib',
      'Sakiat Mekky',
      'Omm El-Masryeen',
      'Giza',
      'Faisal',
      'Cairo University',
      'El Bohoth',
      'Dokki',
      'Opera',
      'Sadat',
      'Mohamed Naguib',
      'Attaba',
      'Al-Shohadaa',
      'Masarra',
      'Rod El-Farag',
      'St. Teresa',
      'Khalafawy',
      'Mezallat',
      'Kolleyyet El-Zeraa',
      'Shubra El-Kheima',
    ];

    final List<String> line3 = [
      'Adly Mansour',
      'Haykstep',
      'Omar Ibn El-Khatab',
      'Qubaa',
      'Hisham Barakat',
      'Nozha',
      'Nady El-Shams',
      'Alf Maskan',
      'Heliopolis',
      'Haroun',
      'Al-Ahram',
      'Kolleyet El Banat',
      'Stadium',
      'Abbasia',
      'Abdo Pasha',
      'El-Geish',
      'Bab El Shariaa',
      'Attaba',
      'Gamal Abdel Nasser',
      'Maspero',
      'Safaa Hegazy',
      'Kit Kat',
      'Sudan',
      'Imbaba',
      'El-Bohy',
      'Al Qawmeyya',
      'Ring Road',
      'Rod El-Farag Corridor',
    ];

    final List<String> line4 = [
      'Adly Mansour',
      'Haykstep',
      'Omar Ibn El-Khatab',
      'Qubaa',
      'Hisham Barakat',
      'Nozha',
      'Nady El-Shams',
      'Alf Maskan',
      'Heliopolis',
      'Haroun',
      'Al-Ahram',
      'Kolleyet El Banat',
      'Stadium',
      'Abbasia',
      'Abdo Pasha',
      'El-Geish',
      'Bab El Shariaa',
      'Attaba',
      'Gamal Abdel Nasser',
      'Maspero',
      'Safaa Hegazy',
      'Kit Kat',
      'El-Tawfikia',
      'Wadi El Nile',
      'Gamaet El-Dowal',
      'Boulak El Dakrour',
      'Cairo University',
    ];

    return MetroService._(
      graph: graph,
      line1: line1,
      line2: line2,
      line3: line3,
      line4: line4,
    );
  }

  List<String> get stations {
    final list = graph.keys.toList();
    list.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Location services are disabled.';
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Location permissions are denied';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Location permissions are permanently denied';
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<Position> convertAddressToCoordinates(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      final loc = locations.first;
      return Position(
        latitude: loc.latitude,
        longitude: loc.longitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0.0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0.0,
      );
    } catch (e) {
      throw 'Address not found: $e';
    }
  }

  Future<String> getNearestStationFromAddress(String address) async {
    final pos = await convertAddressToCoordinates(address);
    return getNearestStation(pos);
  }

  String getNearestStation(Position userPos) {
    String nearest = stationsCoordinates.first.name;
    double minDistance = double.infinity;

    for (final station in stationsCoordinates) {
      final distance = Geolocator.distanceBetween(
        userPos.latitude,
        userPos.longitude,
        station.latitude,
        station.longitude,
      );

      if (distance < minDistance) {
        minDistance = distance;
        nearest = station.name;
      }
    }

    return nearest;
  }

  RouteDetails getRoute(String start, String end) {
    final s = start.trim();
    final e = end.trim();

    if (s.isEmpty || e.isEmpty) {
      throw ArgumentError('Start/End must not be empty.');
    }
    if (!graph.containsKey(s) || !graph.containsKey(e)) {
      throw ArgumentError('Unknown station name(s).');
    }
    if (s == e) {
      return RouteDetails(
        path: [s],
        stops: 0,
        timeMinutes: 0,
        timeFormatted: '0 minutes',
        cost: 0,
        direction: 'You are already at your destination.',
      );
    }

    final path = _bfsPath(s, e);
    if (path.isEmpty) {
      throw StateError('No path found between $s and $e.');
    }

    final stops = path.length - 1;
    final minutes = stops * 2;
    final cost = _ticketPrice(stops);
    final direction = _computeDirection(s, e);
    final timeFormatted = _formatTime(minutes);

    String? interchangeStation;
    for (final station in path) {
      int count = 0;
      if (line1.contains(station)) count++;
      if (line2.contains(station)) count++;
      if (line3.contains(station)) count++;
      if (line4.contains(station)) count++;
      if (count > 1) {
        interchangeStation = station;
        break;
      }
    }

    return RouteDetails(
      path: path,
      stops: stops,
      timeMinutes: minutes,
      timeFormatted: timeFormatted,
      cost: cost,
      direction: direction,
      interchangeStation: interchangeStation,
    );
  }

  // RouteDetails getRoute(String start, String end) {
  //   final s = start.trim();
  //   final e = end.trim();

  //   if (s.isEmpty || e.isEmpty) {
  //     throw ArgumentError('Start/End must not be empty.');
  //   }
  //   if (!graph.containsKey(s) || !graph.containsKey(e)) {
  //     throw ArgumentError('Unknown station name(s).');
  //   }
  //   if (s == e) {
  //     return RouteDetails(
  //       path: [s],
  //       stops: 0,
  //       timeMinutes: 0,
  //       timeFormatted: '0 minutes',
  //       cost: 0,
  //       direction: 'You are already at your destination.',
  //     );
  //   }

  //   final path = _bfsPath(s, e);
  //   if (path.isEmpty) {
  //     throw StateError('No path found between $s and $e.');
  //   }

  //   final stops = path.length - 1;
  //   final minutes = stops * 2;
  //   final cost = _ticketPrice(stops);
  //   final direction = _computeDirection(s, e);
  //   final timeFormatted = _formatTime(minutes);

  //   return RouteDetails(
  //     path: path,
  //     stops: stops,
  //     timeMinutes: minutes,
  //     timeFormatted: timeFormatted,
  //     cost: cost,
  //     direction: direction,
  //   );
  // }

  List<String> _bfsPath(String start, String goal) {
    final queue = Queue<String>();
    final visited = <String>{};
    final parent = <String, String?>{};

    queue.add(start);
    visited.add(start);
    parent[start] = null;

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current == goal) {
        final path = <String>[];
        String? step = goal;
        while (step != null) {
          path.insert(0, step);
          step = parent[step];
        }
        return path;
      }
      for (final neighbor in graph[current] ?? const []) {
        if (!visited.contains(neighbor)) {
          queue.add(neighbor);
          visited.add(neighbor);
          parent[neighbor] = current;
        }
      }
    }
    return [];
  }

  int _ticketPrice(int stations) {
    if (stations <= 9) return 8;
    if (stations <= 16) return 10;
    if (stations <= 23) return 15;
    return 20;
  }

  String _formatTime(int minutes) {
    if (minutes >= 60) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      if (m == 0) return '$h hour${h > 1 ? 's' : ''}';
      return '$h hour${h > 1 ? 's' : ''} and $m minutes';
    }
    return '$minutes minutes';
  }

  String _getDirectionOnLine(
    List<String> line,
    String start,
    String end,
    String dir1,
    String dir2,
  ) {
    final iStart = line.indexOf(start);
    final iEnd = line.indexOf(end);
    if (iStart == -1 || iEnd == -1) return '';
    return (iEnd - iStart) > 0 ? dir1 : dir2;
  }

  String _getMultiLineDirection(
    List<String> lineStart,
    List<String> lineEnd,
    String start,
    String end,
    String common,
    String dir1,
    String dir2,
    String dir3,
    String dir4,
  ) {
    final first = _getDirectionOnLine(lineStart, start, common, dir1, dir2);
    final second = _getDirectionOnLine(lineEnd, common, end, dir3, dir4);
    if (first.isEmpty || second.isEmpty) return '';
    return '$first then $second Line Change Required!!';
  }

  String _computeDirection(String start, String end) {
    String direction = '';
    final routes = [
      [line1, line1, 'El-Marg', 'Helwan'],
      [line2, line2, 'Shubra El-Kheima', 'El-Mounib'],
      [line3, line3, 'Rod El-Farag Corridor', 'Adly Mansour'],
      [line4, line4, 'Cairo University', 'Adly Mansour'],
      [
        line1,
        line3,
        'Gamal Abdel Nasser',
        'El-Marg',
        'Helwan',
        'Rod El-Farag Corridor',
        'Adly Mansour',
      ],
      [
        line3,
        line1,
        'Gamal Abdel Nasser',
        'Rod El-Farag Corridor',
        'Adly Mansour',
        'El-Marg',
        'Helwan',
      ],
      [
        line1,
        line4,
        'Gamal Abdel Nasser',
        'El-Marg',
        'Helwan',
        'Cairo University',
        'Adly Mansour',
      ],
      [
        line4,
        line1,
        'Gamal Abdel Nasser',
        'Cairo University',
        'Adly Mansour',
        'El-Marg',
        'Helwan',
      ],
      [
        line2,
        line3,
        'Attaba',
        'Shubra El-Kheima',
        'El-Mounib',
        'Rod El-Farag Corridor',
        'Adly Mansour',
      ],
      [
        line3,
        line2,
        'Attaba',
        'Rod El-Farag Corridor',
        'Adly Mansour',
        'Shubra El-Kheima',
        'El-Mounib',
      ],
      [
        line2,
        line4,
        'Attaba',
        'Shubra El-Kheima',
        'El-Mounib',
        'Cairo University',
        'Adly Mansour',
      ],
      [
        line4,
        line2,
        'Attaba',
        'Cairo University',
        'Adly Mansour',
        'Shubra El-Kheima',
        'El-Mounib',
      ],
      [
        line1,
        line2,
        'Sadat',
        'El-Marg',
        'Helwan',
        'Shubra El-Kheima',
        'El-Mounib',
      ],
      [
        line2,
        line1,
        'Sadat',
        'Shubra El-Kheima',
        'El-Mounib',
        'El-Marg',
        'Helwan',
      ],
    ];

    for (final route in routes) {
      final l0 = route[0] as List<String>;
      final l1 = route[1] as List<String>;
      if (l0.contains(start) && l1.contains(end)) {
        if (route.length == 4) {
          direction = _getDirectionOnLine(
            l0,
            start,
            end,
            route[2] as String,
            route[3] as String,
          );
        } else {
          direction = _getMultiLineDirection(
            l0,
            l1,
            start,
            end,
            route[2] as String,
            route[3] as String,
            route[4] as String,
            route[5] as String,
            route[6] as String,
          );
        }
        break;
      }
    }
    return direction;
  }
}
