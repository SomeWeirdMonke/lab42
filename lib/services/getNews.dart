import 'dart:convert';
import 'package:http/http.dart' as http;

final String apikey = '083006d907734e56b7e7d8ed6973bb14';

Future<List<NewsModel>> showNews() async {
  Uri uri = Uri.parse(
      'https://newsapi.org/v2/top-headlines?country=us&apiKey=$apikey');  // CHANGED FROM: country=in
  final response = await http.get(uri);

  if (response.statusCode == 200 || response.statusCode == 201) {
    print(response.body);
    Map result = json.decode(response.body);
    List articles = result['articles'];
    print('Articles are - $articles');
    List<NewsModel> news = articles.map((e) => NewsModel.fromjson(e)).toList();
    return news;
  } else {
    print('Error - ${response.statusCode}');
    return [];  // MINIMAL FIX: Return empty list instead of nothing
  }
}

class NewsModel {
  String title, description, content, imageUrl, date;

  NewsModel(
      this.title, this.description, this.content, this.imageUrl, this.date);

  factory NewsModel.fromjson(Map jsondata) {
    return NewsModel(
        jsondata['title'] ?? '',
        jsondata['description'] ?? '',
        jsondata['content'] ?? '',
        jsondata['urlToImage'] ?? 'NoImage',
        jsondata['publishedAt'] ?? '');
  }
}