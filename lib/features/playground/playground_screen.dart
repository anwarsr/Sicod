import 'package:flutter/material.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import '../../core/constants/constants.dart';
import '../../core/widgets/widgets.dart';

class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen> {
  final TextEditingController _codeController = TextEditingController();
  String _output = '';
  bool _isRunning = false;

  final String _defaultCode = '''public class Main {
    public static void main(String[] args) {
        // Tulis kode Java kamu di sini
        System.out.println("Hello, Sicod!");
        
        // Contoh variabel
        String nama = "Siswa SMK";
        int umur = 17;
        
        System.out.println("Nama: " + nama);
        System.out.println("Umur: " + umur + " tahun");
    }
}
''';

  final List<Map<String, String>> _codeExamples = [
    {
      'title': 'Hello World',
      'code': '''public class Main {
    public static void main(String[] args) {
        System.out.println("Hello, World!");
    }
}
''',
    },
    {
      'title': 'Variabel',
      'code': '''public class Main {
    public static void main(String[] args) {
        // Deklarasi variabel
        String nama = "Budi";
        int umur = 17;
        double nilai = 85.5;
        boolean lulus = true;
        
        // Menampilkan nilai variabel
        System.out.println("Nama: " + nama);
        System.out.println("Umur: " + umur);
        System.out.println("Nilai: " + nilai);
        System.out.println("Lulus: " + lulus);
    }
}
''',
    },
    {
      'title': 'Percabangan If-Else',
      'code': '''public class Main {
    public static void main(String[] args) {
        int nilai = 75;
        
        if (nilai >= 80) {
            System.out.println("Nilai A");
        } else if (nilai >= 70) {
            System.out.println("Nilai B");
        } else if (nilai >= 60) {
            System.out.println("Nilai C");
        } else {
            System.out.println("Nilai D");
        }
    }
}
''',
    },
    {
      'title': 'Perulangan For',
      'code': '''public class Main {
    public static void main(String[] args) {
        // Perulangan 1 sampai 5
        for (int i = 1; i <= 5; i++) {
            System.out.println("Angka ke-" + i);
        }
        
        System.out.println("---");
        
        // Perulangan array
        String[] buah = {"Apel", "Mangga", "Jeruk"};
        for (String b : buah) {
            System.out.println("Buah: " + b);
        }
    }
}
''',
    },
  ];

  @override
  void initState() {
    super.initState();
    _codeController.text = _defaultCode;
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _runCode() {
    setState(() {
      _isRunning = true;
      _output = '';
    });

    // Simulasi running code (dalam aplikasi nyata, ini akan terhubung ke compiler)
    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        _isRunning = false;
        _output = '''Hello, Sicod!
Nama: Siswa SMK
Umur: 17 tahun

[Program selesai dengan sukses]''';
      });
    });
  }

  void _clearCode() {
    _codeController.clear();
    setState(() {
      _output = '';
    });
  }

  void _loadExample(String code) {
    _codeController.text = code;
    setState(() {
      _output = '';
    });
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.codePlayground),
        actions: [
          IconButton(
            icon: const Icon(Icons.library_books),
            tooltip: 'Contoh Kode',
            onPressed: () => _showExamplesDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          // Code Editor
          Expanded(
            flex: 3,
            child: Container(
              margin: const EdgeInsets.all(AppSizes.paddingM),
              decoration: BoxDecoration(
                color: AppColors.codeBackground,
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Editor header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingS,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.grey800,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppSizes.radiusM),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.code,
                          color: AppColors.white,
                          size: AppSizes.iconS,
                        ),
                        const SizedBox(width: AppSizes.spaceS),
                        const Text(
                          'Main.java',
                          style: TextStyle(
                            color: AppColors.white,
                            fontFamily: 'monospace',
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppColors.grey400, size: AppSizes.iconS),
                          onPressed: _clearCode,
                          tooltip: 'Hapus Kode',
                        ),
                      ],
                    ),
                  ),
                  // Code input
                  Expanded(
                    child: SingleChildScrollView(
                      child: TextField(
                        controller: _codeController,
                        maxLines: null,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          color: AppColors.white,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(AppSizes.paddingM),
                          hintText: '// Tulis kode Java di sini...',
                          hintStyle: TextStyle(color: AppColors.grey500),
                          filled: false,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
            child: Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: _isRunning ? 'Running...' : 'Jalankan',
                    icon: _isRunning ? null : Icons.play_arrow,
                    isLoading: _isRunning,
                    onPressed: _isRunning ? null : _runCode,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.spaceM),

          // Output
          Expanded(
            flex: 2,
            child: Container(
              margin: const EdgeInsets.fromLTRB(
                AppSizes.paddingM,
                0,
                AppSizes.paddingM,
                AppSizes.paddingM,
              ),
              decoration: BoxDecoration(
                color: AppColors.grey100,
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
                border: Border.all(color: AppColors.grey300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                      vertical: AppSizes.paddingS,
                    ),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.grey300),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.terminal,
                          size: AppSizes.iconS,
                          color: AppColors.grey700,
                        ),
                        const SizedBox(width: AppSizes.spaceS),
                        Text(
                          'Output',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    color: AppColors.grey700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSizes.paddingM),
                      child: Text(
                        _output.isEmpty
                            ? 'Output akan muncul di sini setelah menjalankan kode...'
                            : _output,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: _output.isEmpty
                              ? AppColors.grey500
                              : AppColors.grey900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showExamplesDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.grey300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceM),
                  Text(
                    'Contoh Kode',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
                itemCount: _codeExamples.length,
                itemBuilder: (context, index) {
                  final example = _codeExamples[index];
                  return CustomCard(
                    margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
                    onTap: () => _loadExample(example['code']!),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          example['title']!,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSizes.spaceS),
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusS),
                          child: HighlightView(
                            example['code']!.substring(
                                0,
                                example['code']!.length > 100
                                    ? 100
                                    : example['code']!.length),
                            language: 'java',
                            theme: atomOneDarkTheme,
                            padding: const EdgeInsets.all(AppSizes.paddingS),
                            textStyle: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
