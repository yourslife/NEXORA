import 'package:battery_plus/battery_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NexoraApp());
}

const Color bg = Color(0xFF070B14);
const Color panel = Color(0xFF101827);
const Color panel2 = Color(0xFF151F31);
const Color cyan = Color(0xFF39D9FF);
const Color muted = Color(0xFF8FA3BC);

class NexoraApp extends StatelessWidget {
  const NexoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NEXORA',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cyan,
          brightness: Brightness.dark,
          surface: panel,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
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

  final pages = const [
    HomePage(),
    DevicePage(),
    CalendarPage(),
    WeatherPage(),
    AlertsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        backgroundColor: const Color(0xFF0B1220),
        indicatorColor: cyan.withOpacity(0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.memory_rounded), label: 'Device'),
          NavigationDestination(icon: Icon(Icons.calendar_month_rounded), label: 'Calendar'),
          NavigationDestination(icon: Icon(Icons.cloud_rounded), label: 'Weather'),
          NavigationDestination(icon: Icon(Icons.notifications_active_rounded), label: 'Alerts'),
        ],
      ),
    );
  }
}

class DeviceSnapshot {
  final String device;
  final String manufacturer;
  final String os;
  final String platform;
  final String detail;
  final bool physical;
  final int? battery;

  const DeviceSnapshot({
    required this.device,
    required this.manufacturer,
    required this.os,
    required this.platform,
    required this.detail,
    required this.physical,
    required this.battery,
  });

  static Future<DeviceSnapshot> load() async {
    final info = DeviceInfoPlugin();
    int? batteryLevel;
    try {
      batteryLevel = await Battery().batteryLevel;
    } on PlatformException {
      batteryLevel = null;
    } catch (_) {
      batteryLevel = null;
    }

    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final data = await info.iosInfo;
        return DeviceSnapshot(
          device: data.name,
          manufacturer: 'Apple',
          os: 'iOS ${data.systemVersion}',
          platform: 'iOS',
          detail: 'Model: ${data.model} • ${data.localizedModel}',
          physical: data.isPhysicalDevice,
          battery: batteryLevel,
        );
      }
    } catch (_) {
      // Fall through to Android info below.
    }

    try {
      final data = await info.androidInfo;
      return DeviceSnapshot(
        device: data.model,
        manufacturer: data.manufacturer,
        os: 'Android ${data.version.release}',
        platform: 'Android',
        detail: 'SDK ${data.version.sdkInt} • ${data.hardware}',
        physical: data.isPhysicalDevice,
        battery: batteryLevel,
      );
    } catch (_) {
      return DeviceSnapshot(
        device: 'Unknown device',
        manufacturer: 'Unavailable',
        os: 'Unavailable',
        platform: 'Unknown',
        detail: 'Device information could not be read on this platform.',
        physical: false,
        battery: batteryLevel,
      );
    }
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DeviceSnapshot>(
      future: DeviceSnapshot.load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            const _TopHeader(),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF12354A), Color(0xFF142039), Color(0xFF101827)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: cyan.withOpacity(0.25)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.radar_rounded, color: cyan),
                      SizedBox(width: 8),
                      Text('DEVICE OVERVIEW',
                          style: TextStyle(color: cyan, letterSpacing: 1.5, fontSize: 11, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(data?.device ?? (snapshot.hasError ? 'Device unavailable' : 'Scanning device...'),
                      style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(data == null ? 'Reading available system information' : '${data.manufacturer} • ${data.os}',
                      style: const TextStyle(color: muted)),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(child: _MiniMetric(
                        icon: Icons.battery_charging_full_rounded,
                        label: 'BATTERY',
                        value: data?.battery == null ? '--' : '${data!.battery}%',
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: _MiniMetric(
                        icon: Icons.verified_user_outlined,
                        label: 'DEVICE',
                        value: data == null ? 'Checking' : (data.physical ? 'Physical' : 'Emulator'),
                      )),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            const _SectionTitle('QUICK ACCESS', 'Your tools in one place'),
            const SizedBox(height: 13),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.48,
              children: const [
                _FeatureTile(icon: Icons.memory_rounded, title: 'Device Info', subtitle: 'Hardware & system'),
                _FeatureTile(icon: Icons.shield_outlined, title: 'System Check', subtitle: 'Root & Shizuku (coming)'),
                _FeatureTile(icon: Icons.calendar_month_rounded, title: 'Calendar', subtitle: 'Plan your days'),
                _FeatureTile(icon: Icons.cloud_outlined, title: 'Weather', subtitle: 'Live forecast (coming)'),
              ],
            ),
            const SizedBox(height: 24),
            const _SectionTitle('SYSTEM STATUS', 'A quick look at your device'),
            const SizedBox(height: 12),
            _StatusRow(icon: Icons.info_outline, label: 'Platform', value: data?.platform ?? 'Loading'),
            _StatusRow(icon: Icons.settings_outlined, label: 'System detail', value: data?.detail ?? 'Loading'),
            _StatusRow(icon: Icons.notifications_none_rounded, label: 'Alert service', value: 'Not configured'),
            const SizedBox(height: 12),
            const Text(
              'NEXORA is a utility dashboard. Live weather and emergency alerts will be connected to trusted sources in a later build.',
              style: TextStyle(color: muted, fontSize: 12, height: 1.5),
            ),
          ],
        );
      },
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: cyan.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cyan.withOpacity(0.35)),
          ),
          child: const Icon(Icons.all_inclusive_rounded, color: cyan, size: 27),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NEXORA', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: 2.2)),
              Text('SMART CONTROL CENTER', style: TextStyle(color: muted, fontSize: 9, letterSpacing: 1.4)),
            ],
          ),
        ),
        IconButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Settings will be added in a future update.')),
          ),
          icon: const Icon(Icons.tune_rounded, color: muted),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionTitle(this.title, this.subtitle);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: cyan, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
    ],
  );
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _MiniMetric({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.black.withOpacity(0.18), borderRadius: BorderRadius.circular(15)),
    child: Row(
      children: [
        Icon(icon, color: cyan, size: 19),
        const SizedBox(width: 8),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: muted, fontSize: 9, letterSpacing: 1)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        )),
      ],
    ),
  );
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  const _FeatureTile({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: Colors.white.withOpacity(0.055)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: cyan, size: 23),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: muted, fontSize: 10)),
      ],
    ),
  );
}

class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatusRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(13)),
    child: Row(
      children: [
        Icon(icon, color: cyan, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(color: muted, fontSize: 12))),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
      ],
    ),
  );
}

class DevicePage extends StatelessWidget {
  const DevicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DeviceSnapshot>(
      future: DeviceSnapshot.load(),
      builder: (context, snapshot) {
        final d = snapshot.data;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const _PageHeader(title: 'Device Center', subtitle: 'Hardware and operating system details'),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22), border: Border.all(color: cyan.withOpacity(0.2))),
              child: Column(
                children: [
                  const Icon(Icons.smartphone_rounded, color: cyan, size: 42),
                  const SizedBox(height: 12),
                  Text(d?.device ?? 'Reading device...', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                  Text(d?.manufacturer ?? 'Please wait', style: const TextStyle(color: muted)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _StatusRow(icon: Icons.phone_android, label: 'Platform', value: d?.platform ?? 'Loading'),
            _StatusRow(icon: Icons.system_update_alt, label: 'Operating system', value: d?.os ?? 'Loading'),
            _StatusRow(icon: Icons.memory, label: 'Hardware detail', value: d?.detail ?? 'Loading'),
            _StatusRow(icon: Icons.battery_full, label: 'Battery level', value: d?.battery == null ? 'Unavailable' : '${d!.battery}%'),
            _StatusRow(icon: Icons.phonelink, label: 'Physical device', value: d == null ? 'Loading' : (d.physical ? 'Yes' : 'No / emulator')),
            const SizedBox(height: 10),
            const Text('Only information exposed by the operating system is displayed. Some hardware details are restricted on iOS.',
                style: TextStyle(color: muted, fontSize: 12, height: 1.5)),
          ],
        );
      },
    );
  }
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selected = DateTime.now();

  void shiftMonth(int amount) {
    setState(() => month = DateTime(month.year, month.month + amount));
  }

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final days = DateTime(month.year, month.month + 1, 0).day;
    final offset = (first.weekday + 6) % 7;
    final cells = ((offset + days + 6) ~/ 7) * 7;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const _PageHeader(title: 'Smart Calendar', subtitle: 'Keep your plans in view'),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(22)),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(onPressed: () => shiftMonth(-1), icon: const Icon(Icons.chevron_left_rounded)),
                  Expanded(child: Text('${_monthName(month.month)} ${month.year}',
                      textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17))),
                  IconButton(onPressed: () => shiftMonth(1), icon: const Icon(Icons.chevron_right_rounded)),
                ],
              ),
              const SizedBox(height: 12),
              const Row(
                children: [
                  for (final day in ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'])
                    Expanded(child: Center(child: Text(day, style: TextStyle(color: muted, fontSize: 9, fontWeight: FontWeight.bold)))),
                ],
              ),
              const SizedBox(height: 9),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cells,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 5, crossAxisSpacing: 5),
                itemBuilder: (context, index) {
                  final day = index - offset + 1;
                  if (day < 1 || day > days) return const SizedBox();
                  final date = DateTime(month.year, month.month, day);
                  final isSelected = date.year == selected.year && date.month == selected.month && date.day == selected.day;
                  final today = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => selected = date),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? cyan : (today ? cyan.withOpacity(0.12) : Colors.transparent),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(child: Text('$day', style: TextStyle(
                        color: isSelected ? bg : (today ? cyan : Colors.white),
                        fontWeight: isSelected || today ? FontWeight.bold : FontWeight.normal,
                      ))),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              const Icon(Icons.event_available_rounded, color: cyan),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selected date', style: TextStyle(color: muted, fontSize: 11)),
                  const SizedBox(height: 4),
                  Text('${selected.day} ${_monthName(selected.month)} ${selected.year}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              )),
              const Text('No events', style: TextStyle(color: muted, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text('Event creation and reminders are planned for the next development stage.',
            style: TextStyle(color: muted, fontSize: 12)),
      ],
    );
  }
}

class WeatherPage extends StatelessWidget {
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: const [
      _PageHeader(title: 'Weather Intelligence', subtitle: 'Weather information from trusted sources'),
      SizedBox(height: 22),
      _ComingCard(icon: Icons.cloud_outlined, title: 'Live weather is not connected yet',
        description: 'The next stage will connect a weather provider, with location permission requested only when needed.'),
    ],
  );
}

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: const [
      _PageHeader(title: 'Alert Center', subtitle: 'Important updates and safety notifications'),
      SizedBox(height: 22),
      _ComingCard(icon: Icons.notifications_active_outlined, title: 'Alert service is not connected yet',
        description: 'Emergency alerts will use verified sources. NEXORA will not invent warnings or claim to monitor emergencies without a working source.'),
    ],
  );
}

class _PageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  const _PageHeader({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('NEXORA', style: TextStyle(color: cyan, fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      Text(subtitle, style: const TextStyle(color: muted, fontSize: 12)),
    ],
  );
}

class _ComingCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const _ComingCard({required this.icon, required this.title, required this.description});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: cyan.withOpacity(0.16)),
    ),
    child: Column(
      children: [
        Icon(icon, color: cyan, size: 42),
        const SizedBox(height: 16),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 9),
        Text(description, textAlign: TextAlign.center, style: const TextStyle(color: muted, height: 1.5, fontSize: 12)),
        const SizedBox(height: 16),
        const Chip(
          avatar: Icon(Icons.construction_rounded, size: 16, color: cyan),
          label: Text('Planned feature'),
          backgroundColor: Color(0xFF18283A),
          side: BorderSide.none,
        ),
      ],
    ),
  );
}

String _monthName(int month) {
  const names = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  return names[month - 1];
}
