import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List<String>> showMemes() async {
  try {
    print('🔄 Fetching memes from multiple sources...');

    // Try Reddit first
    List<String> redditMemes = await fetchFromReddit();
    if (redditMemes.isNotEmpty) {
      print('✅ Got ${redditMemes.length} memes from Reddit');
      return redditMemes;
    }

    // Fallback to Imgflip
    List<String> imgflipMemes = await fetchFromImgflip();
    if (imgflipMemes.isNotEmpty) {
      print('✅ Got ${imgflipMemes.length} memes from Imgflip');
      return imgflipMemes;
    }

    // Fallback to a few sample memes (base64 encoded or placeholder URLs)
    List<String> fallbackMemes = [
      'https://i.imgflip.com/1bij.jpg',  // Distracted Boyfriend
      'https://i.imgflip.com/1ur9b0.jpg', // Drake Hotline Bling
      'https://i.imgflip.com/24y43o.jpg', // Change My Mind
      'https://i.imgflip.com/30b1gx.jpg', // Drake Pointing
      'https://i.imgflip.com/1g8my4.jpg', // Two Buttons
    ];

    print('⚠️ Using fallback memes');
    return fallbackMemes;

  } catch (e) {
    print('💥 Exception in showMemes: $e');
    return [];
  }
}

Future<List<String>> fetchFromReddit() async {
  try {
    Uri uri = Uri.parse('https://www.reddit.com/r/memes/top.json?limit=10&t=day');
    final response = await http.get(uri);

    print('📡 Reddit Response: ${response.statusCode}');

    if (response.statusCode == 200) {
      Map map = json.decode(response.body);
      List posts = map['data']['children'];

      List<String> memeUrls = [];
      for (var post in posts) {
        String url = post['data']['url'];
        // Only include direct image URLs
        if ((url.endsWith('.jpg') || url.endsWith('.png') || url.endsWith('.gif')) &&
            !url.contains('v.redd.it') && // Skip videos
            !url.contains('gallery')) {   // Skip galleries
          memeUrls.add(url);
        }
      }

      print('🎯 Reddit memes found: ${memeUrls.length}');
      return memeUrls;
    }
  } catch (e) {
    print('💥 Reddit fetch error: $e');
  }
  return [];
}

Future<List<String>> fetchFromImgflip() async {
  try {
    Uri uri = Uri.parse('https://api.imgflip.com/get_memes');
    final response = await http.get(uri);

    print('📡 Imgflip Response: ${response.statusCode}');

    if (response.statusCode == 200) {
      Map map = json.decode(response.body);
      if (map['success'] == true) {
        List memes = map['data']['memes'];
        List<String> memeUrls = memes
            .take(10)
            .map((meme) => meme['url'] as String)
            .toList();

        print('🎯 Imgflip memes found: ${memeUrls.length}');
        return memeUrls;
      }
    }
  } catch (e) {
    print('💥 Imgflip fetch error: $e');
  }
  return [];
}