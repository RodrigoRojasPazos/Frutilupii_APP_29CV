import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class PdfShiftService {
  static const _endpoint = 'https://api.pdfshift.io/v3/convert/pdf';

  String get _apiKey => dotenv.env['PDFSHIFT_API_KEY'] ?? '';

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_apiKey.isNotEmpty) 'X-API-Key': _apiKey,
      };

  Future<File> generateMoviePdf(Map movie) async {
    debugPrint('PDFShift: Iniciando generación de PDF...');

    final html = _buildMovieHtml(movie);
    debugPrint('PDFShift: HTML generado, ${html.length} caracteres');

    final body = {
      'source': html,
      'sandbox': _apiKey.isEmpty,
    };
    debugPrint('PDFShift: Enviando request a $_endpoint (sandbox=${_apiKey.isEmpty})');

    final res = await http.post(
      Uri.parse(_endpoint),
      headers: _headers,
      body: jsonEncode(body),
    );

    debugPrint('PDFShift: status=${res.statusCode} content-type=${res.headers['content-type']}');

    if (res.statusCode == 401) {
      throw Exception('API key inválida o no configurada. Regístrate en pdfshift.io');
    }
    if (res.statusCode == 403) {
      throw Exception('Sin créditos disponibles en PDFShift');
    }
    if (res.statusCode != 200) {
      final bodyText = String.fromCharCodes(res.bodyBytes);
      throw Exception('PDFShift falló (${res.statusCode}): $bodyText');
    }

    final pdfBytes = res.bodyBytes;
    debugPrint('PDFShift: PDF recibido, ${pdfBytes.length} bytes');

    final title = movie['title'] ?? 'pelicula';
    final safeName = title
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();
    final outputName = 'ficha_$safeName';

    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, '$outputName.pdf'));
    await file.writeAsBytes(pdfBytes);
    debugPrint('PDFShift: PDF guardado en ${file.path}');
    return file;
  }

  String _buildMovieHtml(Map movie) {
    final title = movie['title'] ?? 'Sin título';
    final overview = movie['overview'] ?? 'Sin sinopsis';
    final voteAverage = (movie['vote_average'] ?? 0).toStringAsFixed(1);
    final releaseDate = movie['release_date']?.toString() ?? 'Desconocido';
    final genres = (movie['genres'] as List?)
            ?.map((g) => g['name'] as String)
            .toList() ??
        [];
    final cast = (movie['cast'] as List?) ?? [];
    final posterPath = movie['poster_path'] as String?;
    final posterUrl =
        posterPath != null ? 'https://image.tmdb.org/t/p/w300$posterPath' : '';

    final genresHtml = genres.isNotEmpty
        ? genres.map((g) => '<span class="genre">$g</span>').join('')
        : '<span class="muted">No especificado</span>';

    final castHtml = cast.isNotEmpty
        ? cast
            .take(10)
            .map((c) =>
                '<li>${c['name'] ?? ''} — <em>${c['character'] ?? ''}</em></li>')
            .join('')
        : '<li class="muted">No disponible</li>';

    return '''
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<style>
  @page { size: A4; margin: 0; }
  * { margin: 0; padding: 0; box-sizing: border-box; }
  body {
    font-family: Arial, sans-serif;
    background: #060A2D;
    color: #FFFFFF;
    width: 210mm;
    padding: 30px;
  }
  .header {
    text-align: center;
    border-bottom: 3px solid #D5782F;
    padding-bottom: 20px;
    margin-bottom: 25px;
  }
  .app-name {
    font-size: 12px;
    color: #D5782F;
    letter-spacing: 3px;
    text-transform: uppercase;
    margin-bottom: 8px;
  }
  .title {
    font-size: 28px;
    font-weight: bold;
    color: #FFFFFF;
    margin-bottom: 5px;
  }
  .year {
    font-size: 14px;
    color: #8892B0;
  }
  .content {
    display: flex;
    gap: 25px;
    margin-bottom: 25px;
  }
  .poster {
    width: 150px;
    min-width: 150px;
    height: 225px;
    border-radius: 10px;
    overflow: hidden;
    background: #1A1F3D;
  }
  .poster img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .details { flex: 1; }
  .rating-box {
    display: inline-block;
    background: #D5782F;
    color: #FFFFFF;
    padding: 6px 14px;
    border-radius: 8px;
    font-size: 18px;
    font-weight: bold;
    margin-bottom: 12px;
  }
  .genres { margin-bottom: 12px; }
  .genre {
    display: inline-block;
    background: #1A1F3D;
    border: 1px solid #2A3050;
    color: #8892B0;
    padding: 3px 10px;
    border-radius: 6px;
    font-size: 11px;
    margin: 2px 4px 2px 0;
  }
  .section { margin-bottom: 20px; }
  .section-title {
    font-size: 16px;
    font-weight: bold;
    color: #D5782F;
    border-bottom: 1px solid #2A3050;
    padding-bottom: 6px;
    margin-bottom: 10px;
  }
  .overview {
    font-size: 13px;
    line-height: 1.6;
    color: #CCD6F6;
  }
  .cast-list {
    list-style: none;
    padding: 0;
    columns: 2;
    column-gap: 20px;
  }
  .cast-list li {
    font-size: 12px;
    color: #CCD6F6;
    padding: 3px 0;
    break-inside: avoid;
  }
  .cast-list li em { color: #8892B0; }
  .muted { color: #8892B0; }
  .footer {
    text-align: center;
    border-top: 1px solid #2A3050;
    padding-top: 15px;
    margin-top: 25px;
    font-size: 10px;
    color: #8892B0;
  }
  .footer span { color: #D5782F; }
</style>
</head>
<body>
  <div class="header">
    <div class="app-name">CineRank</div>
    <div class="title">$title</div>
    <div class="year">$releaseDate</div>
  </div>

  <div class="content">
    ${posterUrl.isNotEmpty ? '<div class="poster"><img src="$posterUrl" /></div>' : ''}
    <div class="details">
      <div class="rating-box">⭐ $voteAverage / 10</div>
      <div class="genres">$genresHtml</div>
    </div>
  </div>

  <div class="section">
    <div class="section-title">Sinopsis</div>
    <div class="overview">$overview</div>
  </div>

  <div class="section">
    <div class="section-title">Reparto Principal</div>
    <ul class="cast-list">$castHtml</ul>
  </div>

  <div class="footer">
    Generado por <span>CineRank</span> • Ficha técnica de película
  </div>
</body>
</html>
''';
  }
}
