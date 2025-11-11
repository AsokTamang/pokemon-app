import 'package:flutter/material.dart';
import 'api_service.dart';
import 'database_helper.dart';
import 'pokemon.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';


void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  runApp(const PokemonApp());
}

class PokemonApp extends StatefulWidget {
  const PokemonApp({super.key});

  @override
  State<PokemonApp> createState() => _PokemonAppState();
}

class _PokemonAppState extends State<PokemonApp> {
  late Future<List<Pokemon>> _futurePokemons;

  @override
  void initState() {
    super.initState();
    _futurePokemons = _loadPokemons();
  }

  Future<List<Pokemon>> _loadPokemons() async {
    final db = DatabaseHelper.instance;
    final localCards = await db.getAllPokemons();

    if (localCards.isNotEmpty) {
      // If data is already in SQLite, load it
      return localCards;
    } else {
      // Otherwise fetch from API and store in SQLite
      final apiCards = await ApiService.fetchGreenCards();
      for (var card in apiCards) {
        await db.insertPokemon(card);
      }
      return apiCards;
    }
  }

  void _showLargeImage(String imageUrl, String name) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(imageUrl),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pokémon Green Cards',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Pokémon Green Cards'),
          backgroundColor: Colors.green,
        ),
        body: FutureBuilder<List<Pokemon>>(
          future: _futurePokemons,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No Pokémon found.'));
            }

            final pokemons = snapshot.data!;
            return ListView.builder(
              itemCount: pokemons.length,
              itemBuilder: (context, index) {
                final card = pokemons[index];
                return ListTile(
                  leading: Image.network(card.imageUrl, width: 60, height: 80),
                  title: Text(card.name),
                  onTap: () => _showLargeImage(card.imageUrl, card.name),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
