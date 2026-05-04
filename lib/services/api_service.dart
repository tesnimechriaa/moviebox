import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  // Clé API TMDb - remplacez par votre clé gratuite depuis themoviedb.org
  static const String _apiKey = 'c571872ffdc0a4cb6a95cb91e25f676c';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  // Récupérer les films populaires avec pagination
  static Future<List<Movie>> getPopularMovies({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/popular?api_key=$_apiKey&language=fr-FR&page=$page'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List results = data['results'];
        return results.map((e) => Movie.fromJson(e)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films populaires');
      }
    } catch (e) {
      throw Exception('Erreur de connexion : $e');
    }
  }

  // Récupérer les films les mieux notés avec pagination
  static Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/top_rated?api_key=$_apiKey&language=fr-FR&page=$page'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List results = data['results'];
        return results.map((e) => Movie.fromJson(e)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films top rated');
      }
    } catch (e) {
      throw Exception('Erreur de connexion : $e');
    }
  }

  // Récupérer les films en salle avec pagination
  static Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/movie/now_playing?api_key=$_apiKey&language=fr-FR&page=$page'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List results = data['results'];
        return results.map((e) => Movie.fromJson(e)).toList();
      } else {
        throw Exception('Erreur lors du chargement des films en salle');
      }
    } catch (e) {
      throw Exception('Erreur de connexion : $e');
    }
  }

  // Rechercher un film par nom avec pagination
  static Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/search/movie?api_key=$_apiKey&language=fr-FR&query=$query&page=$page'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List results = data['results'];
        return results.map((e) => Movie.fromJson(e)).toList();
      } else {
        throw Exception('Erreur lors de la recherche');
      }
    } catch (e) {
      throw Exception('Erreur de connexion : $e');
    }
  }
}