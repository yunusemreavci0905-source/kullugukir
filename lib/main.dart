import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const SigaraBirakmaUygulamasi());
}

// TASARIM RENKLERİ (Özel Renk Paleti)
class AppColors {
  static const Color primaryDark = Color(0xFF4E8D7C); // Derin Adaçayı
  static const Color primaryLight = Color(0xFF7FBC9F); // Nane Yeşili
  static const Color accentOrange = Color(0xFFFF8C66); // Mercan
  static const Color bgWhite = Color(0xFFF7F9FA); // Kırık Beyaz
  static const Color textDark = Color(0xFF2D3436); // Koyu Gri
  static const Color textLight = Color(0xFF636E72); // Açık Gri
}

class SigaraBirakmaUygulamasi extends StatelessWidget {
  const SigaraBirakmaUygulamasi({super.key});

  @override
  Widget build(BuildContext context) {
    // Status bar (üst bildirim çubuğu) ayarı
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Küllüğü Kır',
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.bgWhite,
        useMaterial3: true,
        fontFamily: 'Roboto', 
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryDark,
          primary: AppColors.primaryDark,
          secondary: AppColors.accentOrange,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.textDark),
          titleTextStyle: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      home: const KarsilamaSayfasi(),
    );
  }
}

//SAYFA 1: KARŞILAMA EKRANI 
class KarsilamaSayfasi extends StatefulWidget {
  const KarsilamaSayfasi({super.key});

  @override
  State<KarsilamaSayfasi> createState() => _KarsilamaSayfasiState();
}

class _KarsilamaSayfasiState extends State<KarsilamaSayfasi> {
  @override
  void initState() {
    super.initState();
    _kontrolEtVeYonlendir();
  }

  Future<void> _kontrolEtVeYonlendir() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('birakmaTarihi')) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardSayfasi()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryDark, AppColors.primaryLight],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.health_and_safety, size: 80, color: Colors.white),
                ),
                const SizedBox(height: 40),
                const Text(
                  "Küllüğü Kır",
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Yeni ve sağlıklı hayatına\nilk adımı at.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
                const SizedBox(height: 60),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BilgiGirisSayfasi()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentOrange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 5,
                    ),
                    child: const Text("Yolculuğa Başla", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- SAYFA 2: BİLGİ GİRİŞ EKRANI (DESIGNED) ----------------
// ---------------- SAYFA 2: BİLGİ GİRİŞ EKRANI  ----------------
class BilgiGirisSayfasi extends StatefulWidget {
  const BilgiGirisSayfasi({super.key});

  @override
  State<BilgiGirisSayfasi> createState() => _BilgiGirisSayfasiState();
}

class _BilgiGirisSayfasiState extends State<BilgiGirisSayfasi> {
  final TextEditingController _gunlukAdetController = TextEditingController();
  final TextEditingController _paketFiyatiController = TextEditingController();
  DateTime? _secilenTarih;
  TimeOfDay? _secilenSaat;

  // --- Mantık Kısmı (Aynı Kalıyor) ---
  Future<void> _verileriKaydet() async {
    if (_secilenTarih == null ||
        _secilenSaat == null ||
        _gunlukAdetController.text.isEmpty ||
        _paketFiyatiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Bu yolculuk için tüm bilgileri girmelisin."),
          backgroundColor: Colors.redAccent.shade200,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final DateTime tamTarih = DateTime(
      _secilenTarih!.year,
      _secilenTarih!.month,
      _secilenTarih!.day,
      _secilenSaat!.hour,
      _secilenSaat!.minute,
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('birakmaTarihi', tamTarih.toIso8601String());
    await prefs.setInt('gunlukAdet', int.parse(_gunlukAdetController.text));
    await prefs.setDouble('paketFiyati', double.parse(_paketFiyatiController.text));

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const DashboardSayfasi()),
        (route) => false,
      );
    }
  }

  Future<void> _tarihSec(BuildContext context) async {
    final DateTime? secilen = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primaryDark),
          ),
          child: child!,
        );
      },
    );
    if (secilen != null) setState(() => _secilenTarih = secilen);
  }

  Future<void> _saatSec(BuildContext context) async {
    final TimeOfDay? secilen = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppColors.primaryDark),
          ),
          child: child!,
        );
      },
    );
    if (secilen != null) setState(() => _secilenSaat = secilen);
  }

  // --- Yeni Tasarım Widgetları ---

  // Buzlu Cam Efektli Input Alanı
  Widget _buildGlassInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isMoney = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15), // Şeffaf beyaz
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        keyboardType: TextInputType.numberWithOptions(decimal: isMoney),
        cursorColor: Colors.white,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
          border: InputBorder.none,
          icon: Icon(icon, color: Colors.white70),
          suffixText: isMoney ? "TL" : "Dal",
          suffixStyle: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }

  // Büyük Seçim Kutuları
  Widget _buildGlassSelector(String title, String? value, IconData icon, VoidCallback onTap) {
    bool isSelected = value != null;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 128,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withOpacity(0.25) : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.accentOrange.withOpacity(0.5) : Colors.transparent,
              width: 2
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 10),
              Text(
                value ?? title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: isSelected ? 18 : 14,
                ),
              ),
              if (!isSelected)
                 Text("(Dokun)", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ekranın tam boyutu
    return Scaffold(
      extendBodyBehindAppBar: true, // Appbar'ı transparan yapıp arkasına geçmek için
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2C3E50), // Gece mavisi (Derinlik katar)
              AppColors.primaryDark, // Senin ana rengin
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Başlık Kısmı
              const Text(
                "Sözünü Tut.",
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Geçmişi arkanda bırakıp, temiz bir sayfa açıyoruz. Hazır mısın?",
                style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16),
              ),
              const SizedBox(height: 40),

              // Tarih ve Saat Seçimi (Yan Yana)
              Row(
                children: [
                  _buildGlassSelector(
                    "Bırakma\nTarihi",
                    _secilenTarih == null ? null : "${_secilenTarih!.day}.${_secilenTarih!.month}.${_secilenTarih!.year}",
                    Icons.calendar_month_outlined,
                    () => _tarihSec(context),
                  ),
                  const SizedBox(width: 15),
                  _buildGlassSelector(
                    "Bırakma\nSaati",
                    _secilenSaat?.format(context),
                    Icons.access_time,
                    () => _saatSec(context),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              const Text("ALIŞKANLIK DETAYLARI", style: TextStyle(color: AppColors.accentOrange, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 7),

              _buildGlassInput(
                controller: _gunlukAdetController,
                label: "Günde kaç tane içiyordun?",
                icon: Icons.smoke_free,
              ),

              _buildGlassInput(
                controller: _paketFiyatiController,
                label: "Paket fiyatı ne kadardı?",
                icon: Icons.attach_money,
                isMoney: true,
              ),

              const SizedBox(height: 40),

              // Efsanevi Başlangıç Butonu
              SizedBox(
                width: double.infinity,
                height: 65,
                child: ElevatedButton(
                  onPressed: _verileriKaydet,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accentOrange,
                    foregroundColor: Colors.white,
                    elevation: 10,
                    shadowColor: AppColors.accentOrange.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "YENİ HAYATIMA BAŞLA",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              Center(
                child: Text(
                  "Kendin için yaptığın en iyi şey bu olacak.",
                  style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
//SAYFA 3: DASHBOARD 
class DashboardSayfasi extends StatefulWidget {
  const DashboardSayfasi({super.key});

  @override
  State<DashboardSayfasi> createState() => _DashboardSayfasiState();
}

class _DashboardSayfasiState extends State<DashboardSayfasi> {
  DateTime? _baslangicTarihi;
  int _gunlukAdet = 0;
  double _paketFiyati = 0;
  Duration _gecenSure = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _verileriYukle();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_baslangicTarihi != null) {
        setState(() {
          _gecenSure = DateTime.now().difference(_baslangicTarihi!);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verileriYukle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      final tarihStr = prefs.getString('birakmaTarihi');
      if (tarihStr != null) {
        _baslangicTarihi = DateTime.parse(tarihStr);
        _gunlukAdet = prefs.getInt('gunlukAdet') ?? 0;
        _paketFiyati = prefs.getDouble('paketFiyati') ?? 0.0;
      }
    });
  }

  Future<void> _sifirla() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const KarsilamaSayfasi()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double icilmeyenSigara = 0;
    double tasarrufEdilenPara = 0;

    if (_baslangicTarihi != null) {
      final toplamDakika = _gecenSure.inMinutes;
      final dakikaBasinaSigara = _gunlukAdet / (24 * 60);
      icilmeyenSigara = toplamDakika * dakikaBasinaSigara;
      tasarrufEdilenPara = icilmeyenSigara * (_paketFiyati / 20);
    }

    return Scaffold(
      backgroundColor: AppColors.bgWhite,
      body: _baslangicTarihi == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ÜST KISIM
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 60, bottom: 40, left: 20, right: 20),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primaryLight],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Küllüğü Kır", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                          IconButton(onPressed: _sifirla, icon: const Icon(Icons.settings, color: Colors.white70)),
                        ],
                      ),
                      const SizedBox(height: 30),
                      // Dairesel Sayaç
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 200,
                            height: 200,
                            child: CircularProgressIndicator(
                              value: 0.7, 
                              strokeWidth: 15,
                              backgroundColor: Colors.white.withOpacity(0.2),
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentOrange),
                            ),
                          ),
                          Column(
                            children: [
                              Text("${_gecenSure.inDays}", style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white)),
                              const Text("GÜN", style: TextStyle(fontSize: 16, color: Colors.white70, letterSpacing: 2)),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                                child: Text("${_gecenSure.inHours % 24}s ${_gecenSure.inMinutes % 60}dk", style: const TextStyle(color: Colors.white, fontSize: 12)),
                              )
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),

                // --- ALT KISIM ---
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                "Tasarruf",
                                "${tasarrufEdilenPara.toStringAsFixed(0)} TL",
                                Icons.savings_outlined,
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _buildStatCard(
                                "İçilmeyen",
                                "${icilmeyenSigara.toStringAsFixed(0)} Dal",
                                Icons.smoke_free_outlined,
                                AppColors.accentOrange,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 25),
                        const Text("Günlük Motivasyon", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        const SizedBox(height: 15),
                        
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            image: const DecorationImage(
                              image: NetworkImage("https://images.unsplash.com/photo-1441974231531-c6227db76b6e?q=80&w=2000&auto=format&fit=crop"),
                              fit: BoxFit.cover,
                              colorFilter: ColorFilter.mode(Colors.black45, BlendMode.darken)
                            )
                          ),
                          child: const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "\"Ciğerlerin kendini yenilemeye başladı bile.\"",
                                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
                              ),
                              SizedBox(height: 10),
                              Text("Harika gidiyorsun!", style: TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),

                        const SizedBox(height: 25),
                        const Text("Sağlık İyileşmesi", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        const SizedBox(height: 10),
                        
                        _buildHealthTile("Nabız ve Tansiyon", "20 dakika sonra normale döndü.", 1.0),
                        _buildHealthTile("Kandaki Oksijen", "8 saat sonra normale döndü.", _gecenSure.inHours >= 8 ? 1.0 : _gecenSure.inHours / 8),
                        _buildHealthTile("Karbonmonoksit", "12 saat sonra temizlendi.", _gecenSure.inHours >= 12 ? 1.0 : _gecenSure.inHours / 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(color: AppColors.textLight, fontSize: 14)),
          const SizedBox(height: 5),
          Text(value, style: const TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildHealthTile(String title, String subtitle, double progress) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 5, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDark)),
              Icon(
                progress >= 1.0 ? Icons.check_circle : Icons.access_time_filled, 
                color: progress >= 1.0 ? AppColors.primaryDark : Colors.grey[300],
                size: 20,
              )
            ],
          ),
          const SizedBox(height: 5),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[100],
            color: AppColors.primaryLight,
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }
}