import 'package:flutter/material.dart';

void main() => runApp(const SweetLifeApp());

const gold = Color(0xFFFFC247);
const goldDeep = Color(0xFFE6A51E);
const bg = Color(0xFF050505);
const panel = Color(0xFF151515);

class SweetLifeApp extends StatelessWidget {
  const SweetLifeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sweet life Урай',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: gold,
          secondary: goldDeep,
          surface: panel,
        ),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: panel,
          labelStyle: const TextStyle(color: Colors.white70),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(.14)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(.14)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: gold),
          ),
        ),
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [HomePage(), CatalogPage(), BookingPage(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: index, children: pages)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.black,
        indicatorColor: gold.withOpacity(.15),
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: gold), label: 'Главная'),
          NavigationDestination(icon: Icon(Icons.search), selectedIcon: Icon(Icons.search, color: gold), label: 'Каталог'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month, color: gold), label: 'Бронирование'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: gold), label: 'Профиль'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              SizedBox(
                height: 525,
                width: double.infinity,
                child: Image.asset('assets/images/house_evening.webp', fit: BoxFit.cover),
              ),
              Container(
                height: 525,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.black.withOpacity(.78), Colors.transparent, bg],
                    stops: const [0, .48, 1],
                  ),
                ),
              ),
              Positioned(
                top: 10, left: 18, right: 18,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Меню будет добавлено в следующей версии'))), icon: const Icon(Icons.menu, color: gold, size: 30)),
                     IconButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Уведомления появятся после подключения сервера'))), icon: const Icon(Icons.notifications_none, color: gold, size: 28)),
                  ],
                ),
              ),
              Positioned(
                left: 18, top: 105,
                child: SizedBox(width: 158, height: 170, child: Image.asset('assets/images/logo.webp', fit: BoxFit.contain)),
              ),
              Positioned(
                left: 24, right: 24, bottom: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Отдых, который\nостаётся в сердце ❤️', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600, height: 1.2, shadows: [Shadow(color: Colors.black, blurRadius: 10)])),
                    const SizedBox(height: 22),
                    GoldButton(
                      text: 'Забронировать дом',
                      icon: Icons.calendar_month,
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BookingPage())),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Рекомендуемый дом', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                TextButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CatalogPage())), child: const Text('Все →', style: TextStyle(color: gold, fontSize: 17))),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: HouseCard(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HouseDetailsPage()))),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Row(
              children: [
                Expanded(child: QuickTile(icon: Icons.card_giftcard, label: 'Подарочные\nсертификаты', onTap: () => comingSoon(context))),
                const SizedBox(width: 8),
                Expanded(child: QuickTile(icon: Icons.percent, label: 'Акции', onTap: () => comingSoon(context))),
                const SizedBox(width: 8),
                Expanded(child: QuickTile(icon: Icons.chat_bubble_outline, label: 'Отзывы', onTap: () => comingSoon(context))),
                const SizedBox(width: 8),
                Expanded(child: QuickTile(icon: Icons.location_on_outlined, label: 'Карта\nобъектов', onTap: () => comingSoon(context))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

void comingSoon(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Раздел подключим на следующем этапе.')));
}

class HouseCard extends StatelessWidget {
  final VoidCallback onTap;
  const HouseCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 270,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: gold.withOpacity(.75)),
          image: const DecorationImage(image: AssetImage('assets/images/house_evening.webp'), fit: BoxFit.cover),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xE6000000)]),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(alignment: Alignment.topRight, child: Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7), decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(20)), child: const Text('Хит', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)))),
              const Spacer(),
              const Text('Дом «A-frame»', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Row(children: [Icon(Icons.people_outline, size: 19), SizedBox(width: 5), Text('до 4 гостей'), SizedBox(width: 18), Icon(Icons.square_foot, size: 19), SizedBox(width: 5), Text('2 комнаты')]),
              const SizedBox(height: 8),
              const Text('от 8 000 ₽/сутки', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
              const Align(alignment: Alignment.bottomRight, child: Icon(Icons.arrow_circle_right_outlined, color: gold, size: 34)),
            ],
          ),
        ),
      ),
    );
  }
}

class QuickTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const QuickTile({super.key, required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      height: 105,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(color: const Color(0xFF111111), border: Border.all(color: Colors.white12), borderRadius: BorderRadius.circular(16)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: gold, size: 27),
        const SizedBox(height: 7),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, height: 1.15)),
      ]),
    ),
  );
}

class GoldButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback onTap;
  const GoldButton({super.key, required this.text, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity, height: 58,
    child: ElevatedButton.icon(
      onPressed: onTap, icon: Icon(icon, color: Colors.black),
      label: Text(text, style: const TextStyle(color: Colors.black, fontSize: 17, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(backgroundColor: gold, shape: const StadiumBorder(), elevation: 4),
    ),
  );
}

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Каталог отдыха', style: TextStyle(fontWeight: FontWeight.bold))),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      HouseCard(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HouseDetailsPage()))),
      const SizedBox(height: 14),
      ServiceCard(icon: Icons.deck_outlined, title: 'Беседка', subtitle: 'Отдельная аренда или дополнение к дому', price: '7 000 ₽ до 10 часов',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServiceDetailsPage(title: 'Беседка', icon: Icons.deck_outlined, details: 'Беседку можно арендовать отдельно или добавить к бронированию дома. Стоимость — 7 000 ₽ за период до 10 часов. В стоимость входят до 10 человек, каждый дополнительный гость — 700 ₽. Время начала и окончания согласовывается с администратором с учётом доступности.')))),
      const SizedBox(height: 14),
      ServiceCard(icon: Icons.hot_tub_outlined, title: 'Баня', subtitle: 'Дополнение к дому или беседке', price: 'Стоимость уточняется',
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ServiceDetailsPage(title: 'Баня', icon: Icons.hot_tub_outlined, details: 'Баню можно добавить только к бронированию дома или беседки — отдельно она не сдаётся. Один сеанс занимает 4 часа, оплачиваются 3 часа, четвёртый час бесплатно. Можно согласовать несколько сеансов, в том числе в разные дни. Точное время назначает администратор после согласования по телефону.')))),
      const SizedBox(height: 14),
      const Text('Мулымья, Урай', style: TextStyle(color: Colors.white70)),
    ]),
  );
}

class ServiceCard extends StatelessWidget {
  final IconData icon; final String title; final String subtitle; final String price; final VoidCallback onTap;
  const ServiceCard({super.key, required this.icon, required this.title, required this.subtitle, required this.price, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(20), child: Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: gold.withOpacity(.65))),
    child: Row(children: [
      Container(width: 64, height: 64, decoration: BoxDecoration(color: gold.withOpacity(.12), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: gold, size: 34)),
      const SizedBox(width: 14),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 13)),
        const SizedBox(height: 7), Text(price, style: const TextStyle(color: gold, fontWeight: FontWeight.w600)),
      ])),
      const Icon(Icons.arrow_forward_ios, color: gold, size: 18),
    ]),
  ));
}

class ServiceDetailsPage extends StatelessWidget {
  final String title; final IconData icon; final String details;
  const ServiceDetailsPage({super.key, required this.title, required this.icon, required this.details});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: ListView(padding: const EdgeInsets.all(20), children: [
    Container(height: 190, decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: gold.withOpacity(.6))), child: Icon(icon, color: gold, size: 88)),
    const SizedBox(height: 22), Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12), Text(details, style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.white70)),
    const SizedBox(height: 22),
    GoldButton(text: 'Оставить заявку', icon: Icons.phone_in_talk, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BookingPage()))),
    const SizedBox(height: 10), const Text('Условия и точное время подтвердит администратор.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
  ]));
}

class HouseDetailsPage extends StatelessWidget {
  const HouseDetailsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final photos = [
      'aframe_01.webp', 'aframe_02.webp', 'aframe_03.webp',
      'aframe_04.webp', 'aframe_05.webp', 'aframe_06.webp',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Дом «A-frame»')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        SizedBox(height: 260, child: PageView(children: photos.map((p) => Image.asset('assets/images/$p', fit: BoxFit.cover)).toList())),
        Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Дом «A-frame»', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Мулымья, Урай', style: TextStyle(color: gold)),
          const SizedBox(height: 14),
          const Text('Уютный дом для отдыха на природе. 2 комнаты, сауна, парковка и Wi-Fi.', style: TextStyle(fontSize: 16, height: 1.4)),
          const SizedBox(height: 18),
          const Text('Условия проживания', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const InfoLine(icon: Icons.people_outline, text: 'До 4 гостей включено; дополнительный гость — 1 000 ₽/ночь'),
          const InfoLine(icon: Icons.access_time, text: 'Заезд с 15:00, выезд до 12:00'),
          const InfoLine(icon: Icons.wifi, text: 'Wi-Fi и парковка'),
          const InfoLine(icon: Icons.spa_outlined, text: 'Сауна'),
          const SizedBox(height: 18),
          const Text('Стоимость', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          const Text('Будни — 8 000 ₽/ночь\nСуббота, воскресенье и официальные праздники — 12 000 ₽/ночь', style: TextStyle(height: 1.5)),
          const SizedBox(height: 20),
          GoldButton(text: 'Забронировать дом', icon: Icons.calendar_month, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BookingPage()))),
        ])),
      ]),
    );
  }
}

class InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const InfoLine({super.key, required this.icon, required this.text});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: gold, size: 20), const SizedBox(width: 10), Expanded(child: Text(text))]));
}

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});
  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? arrival;
  DateTime? departure;
  int guests = 2;
  final name = TextEditingController();
  final phone = TextEditingController();
  bool consent = false;

  Future<void> chooseDate(bool isArrival) async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: (isArrival ? arrival : departure) ?? now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) => Theme(data: Theme.of(context).copyWith(colorScheme: const ColorScheme.dark(primary: gold, onPrimary: Colors.black, surface: panel)), child: child!),
    );
    if (selected != null) setState(() {
      if (isArrival) {
        arrival = selected;
        if (departure != null && !departure!.isAfter(selected)) departure = null;
      } else {
        departure = selected;
      }
    });
  }

  String fmt(DateTime? d) => d == null ? 'Выбрать дату' : '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  void dispose() { name.dispose(); phone.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Заявка на бронирование')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Дом «A-frame» · Мулымья', style: TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      OutlinedButton.icon(onPressed: () => chooseDate(true), icon: const Icon(Icons.login), label: Text('Заезд: ${fmt(arrival)}')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: arrival == null ? null : () => chooseDate(false), icon: const Icon(Icons.logout), label: Text('Выезд: ${fmt(departure)}')),
      const SizedBox(height: 16),
      const Text('Количество гостей'),
      const SizedBox(height: 8),
      Row(children: [
        IconButton(onPressed: guests > 1 ? () => setState(() => guests--) : null, icon: const Icon(Icons.remove_circle_outline, color: gold)),
        Text('$guests', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        IconButton(onPressed: guests < 10 ? () => setState(() => guests++) : null, icon: const Icon(Icons.add_circle_outline, color: gold)),
        const Expanded(child: Text('Более 4 гостей — по предварительному согласованию', style: TextStyle(color: Colors.white60, fontSize: 12))),
      ]),
      const SizedBox(height: 14),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Ваше имя')),
      const SizedBox(height: 12),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Номер телефона')),
      const SizedBox(height: 14),
      CheckboxListTile(
        value: consent, onChanged: (v) => setState(() => consent = v ?? false),
        activeColor: gold, checkColor: Colors.black, contentPadding: EdgeInsets.zero,
        title: const Text('Согласен(на) с правилами бронирования и обработкой персональных данных', style: TextStyle(fontSize: 12)),
      ),
      const SizedBox(height: 14),
      GoldButton(text: 'Отправить заявку', icon: Icons.send, onTap: () {
        if (arrival == null || departure == null || !departure!.isAfter(arrival!) || name.text.trim().isEmpty || phone.text.trim().isEmpty || !consent) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Заполните все поля, выберите даты и подтвердите согласие.')));
          return;
        }
        showDialog(context: context, builder: (_) => AlertDialog(
          backgroundColor: panel,
          title: const Text('Данные заполнены'),
          content: const Text('Форма готова. Отправка заявки станет доступна после подключения сервера. Сейчас заявка не отправляется владельцу.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Понятно', style: TextStyle(color: gold)))],
        ));
      }),
    ]),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Профиль')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: SizedBox(height: 180, child: Image.asset('assets/images/logo.webp', fit: BoxFit.contain))),
      const SizedBox(height: 20),
      const Text('Добро пожаловать в Sweet life Урай', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 22),
      const ListTile(leading: Icon(Icons.call, color: gold), title: Text('Связаться с нами'), subtitle: Text('Телефон будет добавлен перед публикацией')),
      const ListTile(leading: Icon(Icons.chat, color: gold), title: Text('WhatsApp'), subtitle: Text('Ссылка будет добавлена перед публикацией')),
      const ListTile(leading: Icon(Icons.description_outlined, color: gold), title: Text('Правила проживания')),
      const ListTile(leading: Icon(Icons.privacy_tip_outlined, color: gold), title: Text('Политика конфиденциальности')),
    ]),
  );
}
