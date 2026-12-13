import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:geo_explore/services/country_service.dart';

void main() {
  group('CountryService', () {
    test('fetchAllCountries parsea y ordena alfabéticamente', () async {
      final service = CountryService(
        client: MockClient((request) async {
          expect(request.url.toString(), 'https://www.apicountries.com/countries');
          final body = jsonEncode([
            {'name': 'Zambia', 'alpha3Code': 'ZMB'},
            {'name': 'Ecuador', 'alpha3Code': 'ECU'},
          ]);
          return http.Response(body, 200);
        }),
      );

      final countries = await service.fetchAllCountries();

      expect(countries.length, 2);
      expect(countries.first.name, 'Ecuador');
      expect(countries.last.name, 'Zambia');
    });

    test('decodifica UTF-8 correctamente (acentos)', () async {
      final service = CountryService(
        client: MockClient((request) async {
          final body = jsonEncode([
            {'name': 'Perú', 'alpha3Code': 'PER'},
          ]);
          return http.Response.bytes(utf8.encode(body), 200);
        }),
      );

      final countries = await service.fetchAllCountries();

      expect(countries.first.name, 'Perú');
    });

    test('searchCountries devuelve lista vacía en 404', () async {
      final service = CountryService(
        client: MockClient((request) async => http.Response('Not found', 404)),
      );

      final countries = await service.searchCountries('zzzz');

      expect(countries, isEmpty);
    });

    test('searchCountries codifica la query en la URL', () async {
      late Uri requestedUrl;
      final service = CountryService(
        client: MockClient((request) async {
          requestedUrl = request.url;
          return http.Response('[]', 200);
        }),
      );

      await service.searchCountries('  costa rica  ');

      expect(
        requestedUrl.toString(),
        'https://www.apicountries.com/name/costa%20rica',
      );
    });

    test('lanza Exception ante error HTTP 500', () async {
      final service = CountryService(
        client: MockClient((request) async => http.Response('Server error', 500)),
      );

      await expectLater(
        service.fetchAllCountries(),
        throwsA(isA<Exception>()),
      );
    });

    test('fetchByCode consulta /alpha y parsea el objeto', () async {
      late Uri requestedUrl;
      final service = CountryService(
        client: MockClient((request) async {
          requestedUrl = request.url;
          final body = jsonEncode({
            'name': 'Colombia',
            'alpha3Code': 'COL',
            'capital': 'Bogotá',
            'borders': ['BRA', 'ECU', 'PAN', 'PER', 'VEN'],
          });
          return http.Response.bytes(utf8.encode(body), 200);
        }),
      );

      final country = await service.fetchByCode(' col ');

      expect(requestedUrl.toString(), 'https://www.apicountries.com/alpha/COL');
      expect(country.code, 'COL');
      expect(country.capital, 'Bogotá');
      expect(country.borders, contains('ECU'));
    });

    test('fetchByCode lanza Exception si el código no existe (404)', () async {
      final service = CountryService(
        client: MockClient((request) async => http.Response('Not found', 404)),
      );

      await expectLater(
        service.fetchByCode('XXX'),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'mensaje',
            contains('No se encontró el país con código XXX'),
          ),
        ),
      );
    });
  });
}
