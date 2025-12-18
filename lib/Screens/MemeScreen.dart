import 'package:flutter/material.dart';
import 'package:lab4/services/getMemes.dart';
import 'package:share_plus/share_plus.dart';

class MemeScreen extends StatefulWidget {
  const MemeScreen({Key? key}) : super(key: key);

  @override
  _MemeScreenState createState() => _MemeScreenState();
}

class _MemeScreenState extends State {
  List<String> memeUrls = [];
  bool memeLoading = true;
  bool hasError = false;
  String errorMessage = '';
  int index = 0;

  void getMeme() async {
    setState(() {
      memeLoading = true;
      hasError = false;
    });

    try {
      print('🎯 Starting meme fetch...');
      List<String> newMemes = await showMemes();

      if (newMemes.isEmpty) {
        setState(() {
          hasError = true;
          errorMessage = 'No memes found. Please try again.';
          memeLoading = false;
        });
        return;
      }

      setState(() {
        memeUrls = newMemes;
        memeLoading = false;
        index = 0;
      });
      print('✅ Loaded ${memeUrls.length} memes');

    } catch (e) {
      print('💥 MemeScreen error: $e');
      setState(() {
        hasError = true;
        errorMessage = 'Error loading memes: $e';
        memeLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getMeme();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF28496E),
      appBar: AppBar(
        title: const Text('Memes'),
        centerTitle: true,
        actions: [
          IconButton(
              onPressed: memeUrls.isNotEmpty && !memeLoading
                  ? () => Share.share(memeUrls[index])
                  : null,
              icon: const Icon(Icons.share_rounded)
          ),
          IconButton(
              onPressed: memeLoading ? null : getMeme,
              icon: const Icon(Icons.refresh)
          )
        ],
      ),
      body: _buildContent(size),
      bottomNavigationBar: const Padding(
        padding: EdgeInsets.only(bottom: 20),
        child: Text(
          'Swipe Up for more!',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildContent(Size size) {
    if (memeLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Loading awesome memes...',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }

    if (hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.white,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                errorMessage,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: getMeme,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF28496E),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (memeUrls.isEmpty) {
      return const Center(
        child: Text(
          'No memes available',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return Dismissible(
      key: Key(memeUrls[index]),
      direction: DismissDirection.up,
      onDismissed: (direction) {
        if (direction == DismissDirection.up) {
          setState(() {
            index++;
            if (index >= memeUrls.length) {
              // Reset to start and load more memes
              index = 0;
              getMeme(); // Load fresh memes
            }
          });
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          image: DecorationImage(
            image: NetworkImage(memeUrls[index]),
            fit: BoxFit.cover,
          ),
        ),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.7),
              borderRadius: BorderRadius.circular(25),
            ),
            child: Text(
              'Meme ${index + 1} of ${memeUrls.length}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}