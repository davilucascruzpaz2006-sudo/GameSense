import 'dart:convert';
import 'dart:io' show Platform, Process;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

void main() {
  runApp(const GameSenseApp());
}

// =============================================================================
// TEMA E CORES DO APLICATIVO
// =============================================================================
class AppColors {
  static const bgApp = Color(0xFFF7F8FC);
  static const bgCard = Color(0xFFFFFFFF);
  static const bgMuted = Color(0xFFEEF0F6);
  static const borderLight = Color(0xFFE4E6EF);
  static const borderInput = Color(0xFFCBD0DF);
  static const primary = Color(0xFF3B38C9);
  static const primarySoft = Color(0xFFEEF0FF);
  static const textMain = Color(0xFF14151A);
  static const textSecondary = Color(0xFF5E6278);
  static const textPlaceholder = Color(0xFF7C8197);

  static const greenBg = Color(0xFFDCFCE7);
  static const greenText = Color(0xFF15803D);
  static const yellowBg = Color(0xFFFEF3C7);
  static const yellowText = Color(0xFF92400E);
  static const redBg = Color(0xFFFEE2E2);
  static const redText = Color(0xFFB91C1C);
}

class GameSenseApp extends StatelessWidget {
  const GameSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameSense',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.bgApp,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.bgCard,
        ),
        fontFamily: 'Roboto',
      ),
      home: const GameSenseShell(),
    );
  }
}

// =============================================================================
// MODELOS DE DADOS
// =============================================================================
enum DeviceMode { celular, pc }

enum CompatLevel { good, warn, bad }

class CompatibilityResult {
  final CompatLevel level;
  final String label;
  final String reason;

  const CompatibilityResult({
    required this.level,
    required this.label,
    required this.reason,
  });
}

class PhoneSpec {
  final String name;
  final List<String> codes;
  final int ram;
  final int tier; // 1 = Básico, 2 = Intermediário, 3 = Potente/Gamer

  const PhoneSpec({
    required this.name,
    required this.codes,
    required this.ram,
    required this.tier,
  });
}

class PcPartSuggestion {
  final String name;
  final String description;
  final int tier;
  final bool isDedicatedGpu;

  const PcPartSuggestion({
    required this.name,
    required this.description,
    required this.tier,
    this.isDedicatedGpu = false,
  });
}

class PlatformRequirement {
  final String sizeLabel;
  final double sizeGb;
  final int minRam;
  final int recRam;
  final int minTier;
  final int recTier;
  final int minGpu; // 0 = integrada, 1 = dedicada básica, 2 = dedicada intermediária/potente
  final String reqSummary;
  final String note;

  const PlatformRequirement({
    required this.sizeLabel,
    required this.sizeGb,
    required this.minRam,
    required this.recRam,
    required this.minTier,
    required this.recTier,
    this.minGpu = 0,
    required this.reqSummary,
    required this.note,
  });
}

class GameItem {
  final String id;
  final String name;
  final String letter;
  final Color bgColor;
  final Color letterColor;
  final String genre;
  final bool isFree;
  final String priceMobile;
  final String pricePc;
  final String rating;
  final PlatformRequirement mobile;
  final PlatformRequirement pc;

  const GameItem({
    required this.id,
    required this.name,
    required this.letter,
    required this.bgColor,
    required this.letterColor,
    required this.genre,
    required this.isFree,
    required this.priceMobile,
    required this.pricePc,
    required this.rating,
    required this.mobile,
    required this.pc,
  });
}

// =============================================================================
// BASE DE CELULARES, PEÇAS DE PC E OS 5 JOGOS REAIS
// =============================================================================
const List<PhoneSpec> kPhoneDatabase = [
  PhoneSpec(name: 'Samsung Galaxy A03 Core', codes: ['SM-A032'], ram: 2, tier: 1),
  PhoneSpec(name: 'Samsung Galaxy A05', codes: ['SM-A055'], ram: 4, tier: 1),
  PhoneSpec(name: 'Samsung Galaxy A14', codes: ['SM-A145', 'SM-A146'], ram: 4, tier: 2),
  PhoneSpec(name: 'Samsung Galaxy A15', codes: ['SM-A155', 'SM-A156'], ram: 4, tier: 2),
  PhoneSpec(name: 'Samsung Galaxy A24', codes: ['SM-A245'], ram: 4, tier: 2),
  PhoneSpec(name: 'Samsung Galaxy A34 5G', codes: ['SM-A346'], ram: 6, tier: 2),
  PhoneSpec(name: 'Samsung Galaxy A54 5G', codes: ['SM-A546'], ram: 8, tier: 3),
  PhoneSpec(name: 'Samsung Galaxy A55 5G', codes: ['SM-A556'], ram: 8, tier: 3),
  PhoneSpec(name: 'Samsung Galaxy S23', codes: ['SM-S911'], ram: 8, tier: 3),
  PhoneSpec(name: 'Samsung Galaxy S24 Ultra', codes: ['SM-S928'], ram: 12, tier: 3),
  PhoneSpec(name: 'Motorola Moto E22', codes: ['moto e22'], ram: 2, tier: 1),
  PhoneSpec(name: 'Motorola Moto G14', codes: ['moto g14'], ram: 4, tier: 1),
  PhoneSpec(name: 'Motorola Moto G24', codes: ['moto g24'], ram: 4, tier: 2),
  PhoneSpec(name: 'Motorola Moto G54 5G', codes: ['moto g54'], ram: 8, tier: 2),
  PhoneSpec(name: 'Motorola Moto G84 5G', codes: ['moto g84'], ram: 8, tier: 2),
  PhoneSpec(name: 'Xiaomi Redmi 9A', codes: ['M2006C3LG', 'Redmi 9A'], ram: 2, tier: 1),
  PhoneSpec(name: 'Xiaomi Redmi 12C', codes: ['22120RN86G', 'Redmi 12C'], ram: 3, tier: 1),
  PhoneSpec(name: 'Xiaomi Redmi Note 12', codes: ['23021RAAEG', 'Redmi Note 12'], ram: 4, tier: 2),
  PhoneSpec(name: 'Xiaomi Redmi Note 13', codes: ['23124RA7EO', 'Redmi Note 13'], ram: 6, tier: 2),
  PhoneSpec(name: 'Xiaomi Poco X6 Pro 5G', codes: ['2311DRK48G', 'POCO X6 Pro'], ram: 12, tier: 3),
  PhoneSpec(name: 'iPhone 11', codes: ['iPhone12,1'], ram: 4, tier: 3),
  PhoneSpec(name: 'iPhone 13', codes: ['iPhone14,5'], ram: 4, tier: 3),
  PhoneSpec(name: 'iPhone 14', codes: ['iPhone14,7'], ram: 6, tier: 3),
  PhoneSpec(name: 'iPhone 15', codes: ['iPhone15,4'], ram: 6, tier: 3),
];

const List<PcPartSuggestion> kCpuSuggestions = [
  PcPartSuggestion(name: 'Intel Celeron / Pentium', description: 'Intel · Básico (2 núcleos)', tier: 1),
  PcPartSuggestion(name: 'Intel Core i3', description: 'Intel · Entrada / jogos leves (4 núcleos)', tier: 2),
  PcPartSuggestion(name: 'Intel Core i5', description: 'Intel · Intermediário (6 núcleos)', tier: 3),
  PcPartSuggestion(name: 'Intel Core i7 / i9', description: 'Intel · Alto desempenho (8+ núcleos)', tier: 4),
  PcPartSuggestion(name: 'AMD Athlon', description: 'AMD · Básico (2 núcleos)', tier: 1),
  PcPartSuggestion(name: 'AMD Ryzen 3', description: 'AMD Ryzen · Entrada / jogos leves (4 núcleos)', tier: 2),
  PcPartSuggestion(name: 'AMD Ryzen 5', description: 'AMD Ryzen · Intermediário (6 núcleos)', tier: 3),
  PcPartSuggestion(name: 'AMD Ryzen 7 / 9', description: 'AMD Ryzen · Alto desempenho (8+ núcleos)', tier: 4),
];

const List<PcPartSuggestion> kGpuSuggestions = [
  PcPartSuggestion(
    name: 'Integrada (Intel UHD / HD Graphics)',
    description: 'Integrada · Vem junto com o processador Intel',
    tier: 0,
    isDedicatedGpu: false,
  ),
  PcPartSuggestion(
    name: 'Integrada (AMD Radeon Vega / Graphics)',
    description: 'Integrada · Vem junto com o processador Ryzen',
    tier: 1,
    isDedicatedGpu: false,
  ),
  PcPartSuggestion(
    name: 'NVIDIA GT 1030 / MX350',
    description: 'Dedicada básica · Jogos leves',
    tier: 1,
    isDedicatedGpu: true,
  ),
  PcPartSuggestion(
    name: 'NVIDIA GTX 1050 / GTX 1650',
    description: 'Dedicada intermediária · Roda jogos médios',
    tier: 2,
    isDedicatedGpu: true,
  ),
  PcPartSuggestion(
    name: 'NVIDIA RTX 2060 / 3050 / 3060 / 4060',
    description: 'Dedicada potente · Alto desempenho',
    tier: 3,
    isDedicatedGpu: true,
  ),
  PcPartSuggestion(
    name: 'AMD Radeon RX 550 / RX 580',
    description: 'Dedicada intermediária · Roda jogos médios',
    tier: 2,
    isDedicatedGpu: true,
  ),
  PcPartSuggestion(
    name: 'AMD Radeon RX 6600 / RX 7600',
    description: 'Dedicada potente · Alto desempenho',
    tier: 3,
    isDedicatedGpu: true,
  ),
];

const List<GameItem> kGamesCatalog = [
  GameItem(
    id: 'roblox',
    name: 'Roblox',
    letter: 'R',
    bgColor: Color(0xFFFDE2CE),
    letterColor: Color(0xFF7C2D12),
    genre: 'Sandbox',
    isFree: true,
    priceMobile: 'Grátis',
    pricePc: 'Grátis',
    rating: '4,4',
    mobile: PlatformRequirement(
      sizeLabel: '950 MB',
      sizeGb: 0.95,
      minRam: 3,
      recRam: 4,
      minTier: 1,
      recTier: 2,
      reqSummary: '3 GB RAM · Chip básico',
      note: 'Mapas leves abrem em 3 GB de RAM, mas experiências muito cheias pedem 4 GB para não engasgar.',
    ),
    pc: PlatformRequirement(
      sizeLabel: '1,2 GB',
      sizeGb: 1.2,
      minRam: 4,
      recRam: 8,
      minTier: 1,
      recTier: 2,
      minGpu: 0,
      reqSummary: 'Core i3 / Ryzen 3 · 4 GB RAM',
      note: 'Roda bem mesmo sem placa de vídeo dedicada (vídeo integrado). Com 8 GB de RAM carrega bem mais rápido.',
    ),
  ),
  GameItem(
    id: 'minecraft',
    name: 'Minecraft',
    letter: 'M',
    bgColor: Color(0xFFD1F4E0),
    letterColor: Color(0xFF065F46),
    genre: 'Aventura',
    isFree: false,
    priceMobile: 'R\$ 37,90',
    pricePc: 'R\$ 149,00',
    rating: '4,7',
    mobile: PlatformRequirement(
      sizeLabel: '1,1 GB',
      sizeGb: 1.1,
      minRam: 3,
      recRam: 4,
      minTier: 1,
      recTier: 2,
      reqSummary: '3 GB RAM · Chip básico',
      note: 'Em celulares com 3 GB de RAM, diminua a distância de renderização para 6 chunks nas opções de vídeo.',
    ),
    pc: PlatformRequirement(
      sizeLabel: '2,0 GB',
      sizeGb: 2.0,
      minRam: 4,
      recRam: 8,
      minTier: 2,
      recTier: 3,
      minGpu: 0,
      reqSummary: 'Core i3 / Ryzen 3 · 4 GB RAM',
      note: 'Funciona com vídeo integrado (Intel UHD ou Radeon Vega), mas pede 8 GB de RAM e i5/Ryzen 5 para fluidez.',
    ),
  ),
  GameItem(
    id: 'free-fire',
    name: 'Free Fire',
    letter: 'F',
    bgColor: Color(0xFFFEF0C7),
    letterColor: Color(0xFF78350F),
    genre: 'Tiro',
    isFree: true,
    priceMobile: 'Grátis',
    pricePc: 'Grátis',
    rating: '4,4',
    mobile: PlatformRequirement(
      sizeLabel: '1,5 GB',
      sizeGb: 1.5,
      minRam: 2,
      recRam: 4,
      minTier: 1,
      recTier: 2,
      reqSummary: '2 GB RAM · Chip básico',
      note: 'Feito para funcionar em celulares populares. Com 3 GB ou 4 GB de RAM roda liso no gráfico Padrão.',
    ),
    pc: PlatformRequirement(
      sizeLabel: '2,5 GB',
      sizeGb: 2.5,
      minRam: 4,
      recRam: 8,
      minTier: 2,
      recTier: 3,
      minGpu: 0,
      reqSummary: 'Core i3 / Ryzen 3 · 8 GB RAM',
      note: 'No PC roda pelo Google Play Games ou emulador, o que exige pelo menos 8 GB de RAM para evitar engasgos.',
    ),
  ),
  GameItem(
    id: 'fc-mobile',
    name: 'FC Mobile',
    letter: 'F',
    bgColor: Color(0xFFDCE2FF),
    letterColor: Color(0xFF26237A),
    genre: 'Esportes',
    isFree: true,
    priceMobile: 'Grátis',
    pricePc: 'Grátis',
    rating: '4,3',
    mobile: PlatformRequirement(
      sizeLabel: '1,8 GB',
      sizeGb: 1.8,
      minRam: 3,
      recRam: 4,
      minTier: 2,
      recTier: 2,
      reqSummary: '3 GB RAM · Chip intermediário',
      note: 'Em 3 GB de RAM pode dar pequenas quedas de FPS nas entradas em campo; em 4 GB ou mais roda com fluidez.',
    ),
    pc: PlatformRequirement(
      sizeLabel: '2,2 GB',
      sizeGb: 2.2,
      minRam: 8,
      recRam: 8,
      minTier: 2,
      recTier: 3,
      minGpu: 0,
      reqSummary: 'Core i5 / Ryzen 5 · 8 GB RAM',
      note: 'Versão mobile jogada no PC via Google Play Games / emulador. Precisa de 8 GB de RAM e processador intermediário.',
    ),
  ),
  GameItem(
    id: 'efootball',
    name: 'eFootball',
    letter: 'E',
    bgColor: Color(0xFFFDE2CE),
    letterColor: Color(0xFF7C2D12),
    genre: 'Esportes',
    isFree: true,
    priceMobile: 'Grátis',
    pricePc: 'Grátis',
    rating: '4,2',
    mobile: PlatformRequirement(
      sizeLabel: '3,2 GB',
      sizeGb: 3.2,
      minRam: 4,
      recRam: 6,
      minTier: 2,
      recTier: 2,
      reqSummary: '4 GB RAM · Chip intermediário',
      note: 'Jogo de futebol mais exigente no celular. Abaixo de 4 GB de RAM costuma fechar ou travar muito.',
    ),
    pc: PlatformRequirement(
      sizeLabel: '45,0 GB',
      sizeGb: 45.0,
      minRam: 8,
      recRam: 16,
      minTier: 3,
      recTier: 3,
      minGpu: 2,
      reqSummary: 'Core i5 / Ryzen 5 · GPU Dedicada',
      note: 'No PC (Steam) usa gráficos de console e exige placa de vídeo dedicada (GTX 1050, GTX 1650 ou RX 580) e 8 GB de RAM.',
    ),
  ),
];

// =============================================================================
// SHELL PRINCIPAL COM DETECÇÃO DETALHADA DE HARDWARE
// =============================================================================
class GameSenseShell extends StatefulWidget {
  const GameSenseShell({super.key});

  @override
  State<GameSenseShell> createState() => _GameSenseShellState();
}

class _GameSenseShellState extends State<GameSenseShell> {
  int _navIndex = 0; // 0: Início, 1: Buscar, 2: Favoritos, 3: Conta

  // Controla se usa o hardware detectado automaticamente ou simulação manual
  bool _isTestingOtherDevice = false;
  bool _isDetecting = true;

  // Dados detalhados detectados automaticamente
  DeviceMode _autoMode = DeviceMode.celular;
  String _autoDeviceTitle = 'Identificando aparelho...';
  String _autoCpuBrand = 'Detectando...'; // Ex: AMD Ryzen, Intel Core, Snapdragon...
  String _autoCpuModel = 'Detectando...'; // Ex: AMD Ryzen 5 5600G
  String _autoCoresLabel = 'Detectando...'; // Ex: 6 físicos · 12 lógicos
  String _autoRamLabel = 'Detectando...'; // Ex: 16 GB RAM
  String _autoGpuModel = 'Não identificada'; // Ex: NVIDIA GeForce RTX 3060
  String _autoGpuType = 'Opcional'; // 'Integrada' | 'Dedicada' | 'Opcional'
  String? _autoBrowserNote;

  // Valores numéricos usados pelo motor de compatibilidade (automático)
  String _autoPhoneModel = 'Smartphone Android';
  int _autoPhoneRam = 4;
  int _autoPhoneTier = 2;
  String _autoPcCpuName = 'Processador padrão';
  int _autoPcCpuTier = 2;
  int _autoPcRam = 8;
  String _autoPcGpuName = 'Vídeo integrado';
  int _autoPcGpuTier = 0;

  // Dados escolhidos manualmente quando o usuário ativa "Testar outro"
  DeviceMode _customMode = DeviceMode.pc;
  final TextEditingController _phoneController = TextEditingController();
  String _customPhoneModel = 'Samsung Galaxy A14';
  int _customPhoneRam = 4;
  int _customPhoneTier = 2;
  int _customPhoneStorage = 64;
  bool _showMobileExtra = false;
  bool _showPhoneSuggestions = false;

  final TextEditingController _cpuController = TextEditingController();
  final TextEditingController _gpuController = TextEditingController();
  String _customPcCpuName = '';
  int _customPcCpuTier = 2;
  int _customPcRam = 8;
  String _customPcGpuName = '';
  int _customPcGpuTier = 0;
  bool _showPcHelp = false;
  bool _showCpuSuggestions = false;
  bool _showGpuSuggestions = false;

  // Filtros da Tela de Resultados
  final TextEditingController _searchGameController = TextEditingController();
  String _searchQuery = '';
  String _genreFilter = 'Todos';
  String _priceFilter = 'Todos';
  String _perfFilter = 'Todos';

  // Favoritos em memória
  final Set<String> _favorites = {};

  // Getters ativos
  DeviceMode get _activeMode => _isTestingOtherDevice ? _customMode : _autoMode;
  String get _activePhoneModel => _isTestingOtherDevice ? _customPhoneModel : _autoPhoneModel;
  int get _activePhoneRam => _isTestingOtherDevice ? _customPhoneRam : _autoPhoneRam;
  int get _activePhoneTier => _isTestingOtherDevice ? _customPhoneTier : _autoPhoneTier;
  int get _activePhoneStorage => _isTestingOtherDevice ? _customPhoneStorage : 64;

  String get _activePcCpuName => _isTestingOtherDevice ? _customPcCpuName : _autoPcCpuName;
  int get _activePcCpuTier => _isTestingOtherDevice ? _customPcCpuTier : _autoPcCpuTier;
  int get _activePcRam => _isTestingOtherDevice ? _customPcRam : _autoPcRam;
  String get _activePcGpuName => _isTestingOtherDevice ? _customPcGpuName : _autoPcGpuName;
  int get _activePcGpuTier => _isTestingOtherDevice ? _customPcGpuTier : _autoPcGpuTier;

  @override
  void initState() {
    super.initState();
    _detectCurrentDeviceHardware();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _cpuController.dispose();
    _gpuController.dispose();
    _searchGameController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // CLASSIFICAÇÃO DE FABRICANTE DE CPU E TIPO DE GPU (INTEGRADA VS DEDICADA)
  // ---------------------------------------------------------------------------
  String _detectCpuBrand(String rawCpu) {
    final t = rawCpu.toLowerCase();
    if (t.contains('ryzen')) return 'AMD Ryzen';
    if (t.contains('athlon')) return 'AMD Athlon';
    if (t.contains('amd')) return 'AMD';
    if (t.contains('intel')) return 'Intel';
    if (t.contains('apple') || t.contains('m1') || t.contains('m2') || t.contains('m3') || t.contains('m4')) {
      return 'Apple Silicon';
    }
    return 'Processador';
  }

  bool _isGpuDedicated(String gpuName) {
    final t = gpuName.toLowerCase();
    if (t.isEmpty) return false;
    if (t.contains('uhd') || t.contains('hd graphics') || t.contains('iris') || t.contains('radeon(tm) graphics')) {
      return false;
    }
    if (RegExp(r'nvidia|geforce|rtx|gtx|quadro|radeon\s*rx|radeon\s*pro|radeon\s*r[579]|intel.*arc').hasMatch(t)) {
      return true;
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // IDENTIFICAÇÃO AUTOMÁTICA COMPLETA DO HARDWARE
  // ---------------------------------------------------------------------------
  Future<void> _detectCurrentDeviceHardware() async {
    setState(() {
      _isDetecting = true;
      _autoDeviceTitle = 'Identificando hardware...';
      _autoCpuBrand = 'Analisando...';
      _autoCpuModel = 'Lendo processador...';
      _autoCoresLabel = 'Lendo núcleos...';
      _autoRamLabel = 'Lendo RAM...';
      _autoGpuModel = 'Verificando vídeo...';
      _autoGpuType = 'Opcional';
      _autoBrowserNote = null;
    });

    final deviceInfo = DeviceInfoPlugin();

    try {
      if (!kIsWeb && Platform.isWindows) {
        final win = await deviceInfo.windowsInfo;
        String cpuModel = 'Processador Windows';
        String cpuBrand = 'Processador';
        int physicalCores = 0;
        int logicalCores = win.numberOfCores;
        int ramGb = (win.systemMemoryInMegabytes / 1024).round();
        String gpuModel = 'Vídeo integrado padrão';
        String gpuType = 'Integrada';
        int gpuTier = 0;

        // Consulta nativa via PowerShell (Get-CimInstance) para ler CPU, núcleos físicos/lógicos, RAM e GPUs
        try {
          const psScript = r'''
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1 Name, NumberOfCores, NumberOfLogicalProcessors
$ram = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory
$gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notlike '*Basic Display*' -and $_.Name -notlike '*Remote*' } | Select-Object Name)
[PSCustomObject]@{
  cpuName = $cpu.Name
  physicalCores = $cpu.NumberOfCores
  logicalCores = $cpu.NumberOfLogicalProcessors
  totalRamBytes = $ram
  gpus = $gpus
} | ConvertTo-Json -Compress
''';
          final result = await Process.run(
            'powershell',
            ['-NoProfile', '-NonInteractive', '-Command', psScript],
          );

          if (result.exitCode == 0 && result.stdout.toString().trim().isNotEmpty) {
            final decoded = jsonDecode(result.stdout.toString().trim());
            if (decoded is Map<String, dynamic>) {
              final rawCpu = (decoded['cpuName'] ?? '').toString().trim();
              if (rawCpu.isNotEmpty) {
                cpuModel = rawCpu;
                cpuBrand = _detectCpuBrand(rawCpu);
              }
              if (decoded['physicalCores'] is int) {
                physicalCores = decoded['physicalCores'] as int;
              }
              if (decoded['logicalCores'] is int) {
                logicalCores = decoded['logicalCores'] as int;
              }
              if (decoded['totalRamBytes'] is num) {
                final bytes = (decoded['totalRamBytes'] as num).toDouble();
                if (bytes > 0) {
                  ramGb = (bytes / (1024 * 1024 * 1024)).round();
                }
              }

              final gpusRaw = decoded['gpus'];
              if (gpusRaw is List && gpusRaw.isNotEmpty) {
                final gpuNames = gpusRaw
                    .map((e) => (e is Map ? (e['Name'] ?? '').toString().trim() : ''))
                    .where((name) => name.isNotEmpty)
                    .toList();

                if (gpuNames.isNotEmpty) {
                  final dedicated = gpuNames.where(_isGpuDedicated).firstOrNull;
                  if (dedicated != null) {
                    gpuModel = dedicated;
                    gpuType = 'Dedicada';
                    gpuTier = _inferGpuTier(dedicated);
                  } else {
                    gpuModel = gpuNames.first;
                    gpuType = 'Integrada';
                    gpuTier = _inferGpuTier(gpuNames.first);
                  }
                }
              }
            }
          }
        } catch (_) {
          // Fallback caso o PowerShell esteja bloqueado por política do sistema
          final procEnv = Platform.environment['PROCESSOR_IDENTIFIER'] ?? '';
          cpuBrand = _detectCpuBrand(procEnv);
          cpuModel = '$cpuBrand ($logicalCores núcleos lógicos)';
        }

        final normalizedRam = ramGb >= 24
            ? 32
            : ramGb >= 12
                ? 16
                : ramGb >= 6
                    ? 8
                    : 4;
        final cpuTier = _inferCpuTier(cpuModel, fallbackCores: logicalCores);
        final coresText = physicalCores > 0
            ? '$physicalCores físicos · $logicalCores lógicos'
            : '$logicalCores núcleos lógicos';

        setState(() {
          _autoMode = DeviceMode.pc;
          _autoDeviceTitle = 'PC Windows (${win.computerName})';
          _autoCpuBrand = cpuBrand;
          _autoCpuModel = cpuModel;
          _autoCoresLabel = coresText;
          _autoRamLabel = '$ramGb GB de RAM';
          _autoGpuModel = gpuModel;
          _autoGpuType = gpuType;

          _autoPcCpuName = cpuModel;
          _autoPcCpuTier = cpuTier;
          _autoPcRam = normalizedRam;
          _autoPcGpuName = '$gpuModel ($gpuType)';
          _autoPcGpuTier = gpuTier;
          _isDetecting = false;
        });
      } else if (!kIsWeb && Platform.isAndroid) {
        final android = await deviceInfo.androidInfo;
        final rawModel = '${android.manufacturer} ${android.model}'.trim();
        final searchTarget = rawModel.toLowerCase();

        final match = kPhoneDatabase.where((p) {
          return p.codes.any((c) => searchTarget.contains(c.toLowerCase())) ||
              searchTarget.contains(p.name.toLowerCase());
        }).firstOrNull;

        final detectedModel = match?.name ??
            (rawModel.isNotEmpty
                ? '${rawModel[0].toUpperCase()}${rawModel.substring(1)}'
                : 'Smartphone Android');

        final ramMb = android.data['physicalRamSize'];
        final detectedRam = (ramMb is int && ramMb > 0)
            ? (ramMb / 1024).round()
            : (match?.ram ?? 4);
        final detectedTier = match?.tier ?? (detectedRam >= 6 ? 3 : (detectedRam >= 4 ? 2 : 1));
        final logicalCores = Platform.numberOfProcessors;
        final soc = (android.data['socModel'] ?? android.hardware).toString().trim();

        setState(() {
          _autoMode = DeviceMode.celular;
          _autoDeviceTitle = detectedModel;
          _autoCpuBrand = 'Chip Mobile';
          _autoCpuModel = soc.isNotEmpty && soc != 'unknown' ? soc : 'Processador Android';
          _autoCoresLabel = '$logicalCores núcleos lógicos';
          _autoRamLabel = '$detectedRam GB de RAM';
          _autoGpuModel = 'GPU integrada do chip';
          _autoGpuType = 'Integrada';

          _autoPhoneModel = detectedModel;
          _autoPhoneRam = detectedRam;
          _autoPhoneTier = detectedTier;
          _isDetecting = false;
        });
      } else if (!kIsWeb && Platform.isIOS) {
        final ios = await deviceInfo.iosInfo;
        final machine = ios.utsname.machine;
        final match = kPhoneDatabase.where((p) => p.codes.contains(machine)).firstOrNull;

        final detectedModel = match?.name ?? (ios.name.isNotEmpty ? ios.name : 'Apple iPhone');
        final detectedRam = match?.ram ?? 4;
        final detectedTier = match?.tier ?? 3;
        final logicalCores = Platform.numberOfProcessors;

        setState(() {
          _autoMode = DeviceMode.celular;
          _autoDeviceTitle = detectedModel;
          _autoCpuBrand = 'Apple Silicon';
          _autoCpuModel = 'Chip Apple ($machine)';
          _autoCoresLabel = '$logicalCores núcleos lógicos';
          _autoRamLabel = '$detectedRam GB de RAM';
          _autoGpuModel = 'GPU Apple integrada';
          _autoGpuType = 'Integrada';

          _autoPhoneModel = detectedModel;
          _autoPhoneRam = detectedRam;
          _autoPhoneTier = detectedTier;
          _isDetecting = false;
        });
      } else if (!kIsWeb && Platform.isMacOS) {
        final mac = await deviceInfo.macOsInfo;
        final ramGbRaw = (mac.memorySize / (1024 * 1024 * 1024)).round();
        final normalizedRam = ramGbRaw >= 24 ? 32 : (ramGbRaw >= 12 ? 16 : 8);
        final cores = mac.activeCPUs;

        setState(() {
          _autoMode = DeviceMode.pc;
          _autoDeviceTitle = 'Mac (${mac.model})';
          _autoCpuBrand = 'Apple / Intel';
          _autoCpuModel = mac.arch;
          _autoCoresLabel = '$cores núcleos lógicos';
          _autoRamLabel = '$ramGbRaw GB de RAM';
          _autoGpuModel = 'GPU integrada Mac';
          _autoGpuType = 'Integrada';

          _autoPcCpuName = 'Mac ($cores núcleos)';
          _autoPcCpuTier = cores >= 8 ? 3 : 2;
          _autoPcRam = normalizedRam;
          _autoPcGpuName = 'GPU integrada Mac';
          _autoPcGpuTier = 1;
          _isDetecting = false;
        });
      } else {
        // Execução via Navegador Web (Chrome / Edge / Safari)
        final web = await deviceInfo.webBrowserInfo;
        final ua = (web.userAgent ?? '').toLowerCase();
        final isMobileBrowser = ua.contains('android') || ua.contains('iphone') || ua.contains('ipad');
        final logicalCores = web.hardwareConcurrency ?? 4;
        final memRaw = web.deviceMemory?.round() ?? (isMobileBrowser ? 4 : 8);

        if (isMobileBrowser) {
          final match = kPhoneDatabase.where((p) {
            return p.codes.any((c) => ua.contains(c.toLowerCase()));
          }).firstOrNull;
          final phoneName = match?.name ?? (ua.contains('iphone') ? 'Apple iPhone' : 'Smartphone Android');
          final phoneRam = match?.ram ?? (memRaw >= 6 ? 6 : 4);

          setState(() {
            _autoMode = DeviceMode.celular;
            _autoDeviceTitle = phoneName;
            _autoCpuBrand = 'Mobile';
            _autoCpuModel = 'Chip identificado via navegador';
            _autoCoresLabel = '$logicalCores núcleos lógicos';
            _autoRamLabel = '$phoneRam GB de RAM';
            _autoGpuModel = 'GPU integrada';
            _autoGpuType = 'Integrada';
            _autoBrowserNote = 'No app instalado (APK), o modelo exato do chip e hardware são lidos diretamente.';

            _autoPhoneModel = phoneName;
            _autoPhoneRam = phoneRam;
            _autoPhoneTier = match?.tier ?? 2;
            _isDetecting = false;
          });
        } else {
          final normalizedRam = memRaw >= 16 ? 16 : (memRaw >= 8 ? 8 : 4);
          final cpuTier = logicalCores >= 12
              ? 4
              : logicalCores >= 8
                  ? 3
                  : logicalCores >= 4
                      ? 2
                      : 1;

          setState(() {
            _autoMode = DeviceMode.pc;
            _autoDeviceTitle = 'Computador (Navegador Web)';
            _autoCpuBrand = 'Oculto pelo navegador';
            _autoCpuModel = 'Ryzen / Intel (bloqueado no Chrome)';
            _autoCoresLabel = '$logicalCores núcleos lógicos';
            _autoRamLabel = '~$memRaw GB de RAM';
            _autoGpuModel = 'Opcional / não informada pelo navegador';
            _autoGpuType = 'Opcional';
            _autoBrowserNote =
                'Por privacidade, o navegador oculta o modelo do Ryzen/Intel, núcleos físicos e GPU. No app Windows (.exe), tudo aparece automaticamente.';

            _autoPcCpuName = 'CPU ($logicalCores núcleos lógicos)';
            _autoPcCpuTier = cpuTier;
            _autoPcRam = normalizedRam;
            _autoPcGpuName = 'Vídeo integrado';
            _autoPcGpuTier = 0;
            _isDetecting = false;
          });
        }
      }
    } catch (_) {
      setState(() {
        _autoMode = DeviceMode.pc;
        _autoDeviceTitle = 'Computador';
        _autoCpuBrand = 'Não identificado';
        _autoCpuModel = 'Processador padrão';
        _autoCoresLabel = '4 núcleos';
        _autoRamLabel = '8 GB de RAM';
        _autoGpuModel = 'Vídeo integrado';
        _autoGpuType = 'Integrada';
        _isDetecting = false;
      });
    }
  }

  // ---------------------------------------------------------------------------
  // INFERÊNCIA INTELIGENTE DE PEÇAS DIGITADAS
  // ---------------------------------------------------------------------------
  int _inferCpuTier(String text, {int fallbackCores = 4}) {
    final t = text.toLowerCase();
    if (t.isEmpty) return fallbackCores >= 8 ? 3 : 2;
    if (RegExp(r'celeron|pentium|athlon|atom|dual\s*core').hasMatch(t)) return 1;
    if (RegExp(r'i7|i9|ryzen\s*7|ryzen\s*9|xeon').hasMatch(t)) return 4;
    if (RegExp(r'i5|ryzen\s*5').hasMatch(t)) return 3;
    if (RegExp(r'i3|ryzen\s*3').hasMatch(t)) return 2;
    return fallbackCores >= 12 ? 4 : (fallbackCores >= 8 ? 3 : 2);
  }

  int _inferGpuTier(String text) {
    final t = text.toLowerCase();
    if (t.isEmpty || RegExp(r'integrada|não|nao|sem placa|uhd|hd graphics|iris').hasMatch(t)) {
      return 0;
    }
    if (RegExp(r'rtx|rx\s*6|rx\s*7|gtx\s*1660|gtx\s*1070|gtx\s*1080|arc\s*a7').hasMatch(t)) {
      return 3;
    }
    if (RegExp(r'gtx\s*1050|gtx\s*1060|gtx\s*1650|rx\s*550|rx\s*560|rx\s*570|rx\s*580|arc\s*a3').hasMatch(t)) {
      return 2;
    }
    if (RegExp(r'vega|gt\s*1030|gt\s*730|mx|radeon').hasMatch(t)) {
      return 1;
    }
    return 1;
  }

  // ---------------------------------------------------------------------------
  // MOTOR DE COMPATIBILIDADE (Roda bem / Pode travar / Não roda)
  // ---------------------------------------------------------------------------
  CompatibilityResult _evaluateGame(GameItem game) {
    if (_activeMode == DeviceMode.celular) {
      final spec = game.mobile;
      if (_activePhoneStorage < spec.sizeGb + 2) {
        return CompatibilityResult(
          level: CompatLevel.bad,
          label: 'Não roda',
          reason: 'Falta espaço livre: o jogo precisa de ${spec.sizeLabel} e o aparelho tem $_activePhoneStorage GB livres.',
        );
      }
      if (_activePhoneRam < spec.minRam || (_activePhoneTier < spec.minTier && _activePhoneRam <= spec.minRam)) {
        return CompatibilityResult(
          level: CompatLevel.bad,
          label: 'Não roda',
          reason: 'Exige no mínimo ${spec.minRam} GB de RAM. Com $_activePhoneRam GB de RAM o jogo fecha ou não abre.',
        );
      }
      if (_activePhoneRam < spec.recRam || _activePhoneTier < spec.recTier) {
        return CompatibilityResult(
          level: CompatLevel.warn,
          label: 'Pode travar',
          reason: 'Abre no aparelho ($_activePhoneRam GB RAM), mas o ideal são ${spec.recRam} GB. Deixe os gráficos no Baixo.',
        );
      }
      return CompatibilityResult(
        level: CompatLevel.good,
        label: 'Roda bem',
        reason: 'O aparelho ($_activePhoneRam GB de RAM) atende com folga aos requisitos deste jogo.',
      );
    } else {
      final spec = game.pc;
      if (_activePcRam < spec.minRam || _activePcCpuTier < spec.minTier || _activePcGpuTier < spec.minGpu) {
        String motivo = 'Exige pelo menos ${spec.reqSummary}.';
        if (_activePcGpuTier < spec.minGpu) {
          motivo =
              'Este jogo exige placa de vídeo dedicada (como GTX 1050, GTX 1650 ou RX 580). Com vídeo integrado ele não roda bem.';
        } else if (_activePcRam < spec.minRam) {
          motivo = 'Exige pelo menos ${spec.minRam} GB de memória RAM no computador.';
        } else if (_activePcCpuTier < spec.minTier) {
          motivo = 'O processador deste PC está abaixo do mínimo exigido por este jogo.';
        }
        return CompatibilityResult(
          level: CompatLevel.bad,
          label: 'Não roda',
          reason: motivo,
        );
      }
      if (_activePcRam < spec.recRam ||
          _activePcCpuTier < spec.recTier ||
          (_activePcGpuTier < 1 && game.id == 'minecraft')) {
        return CompatibilityResult(
          level: CompatLevel.warn,
          label: 'Pode travar',
          reason: 'Atende ao mínimo das peças, mas recomendamos reduzir a qualidade gráfica para evitar quedas de FPS.',
        );
      }
      return const CompatibilityResult(
        level: CompatLevel.good,
        label: 'Roda bem',
        reason: 'As peças do computador atendem perfeitamente para rodar este jogo com fluidez.',
      );
    }
  }

  String _getDeviceSummary() {
    if (_activeMode == DeviceMode.celular) {
      final ramTxt = _activePhoneRam == 12 ? '12 GB+ de RAM' : '$_activePhoneRam GB de RAM';
      return '$_activePhoneModel · $ramTxt';
    } else {
      final cpuTxt = (_activePcCpuName.isEmpty ? 'CPU padrão' : _activePcCpuName).split('(').first.trim();
      final gpuTxt = (_activePcGpuName.isEmpty ? 'Vídeo integrado' : _activePcGpuName).trim();
      final ramTxt = _activePcRam == 32 ? '32 GB+ RAM' : '$_activePcRam GB RAM';
      return '$cpuTxt · $ramTxt · $gpuTxt';
    }
  }

  String _getPriceLabel(GameItem game) {
    if (game.isFree) return 'Grátis';
    return _activeMode == DeviceMode.celular ? game.priceMobile : game.pricePc;
  }

  // ---------------------------------------------------------------------------
  // CONSTRUÇÃO DA INTERFACE PRINCIPAL
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _navIndex,
          children: [
            _buildHomeScreen(),
            _buildResultsScreen(),
            _buildFavoritesScreen(),
            _buildAccountScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: BottomNavigationBar(
        currentIndex: _navIndex,
        onTap: (index) => setState(() => _navIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.bgCard,
        elevation: 0,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_rounded),
            label: 'Buscar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border_rounded),
            activeIcon: Icon(Icons.favorite_rounded),
            label: 'Favoritos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Conta',
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TELA 1: INÍCIO
  // ===========================================================================
  Widget _buildHomeScreen() {
    final sortedLight = [...kGamesCatalog]..sort((a, b) {
        final sizeA = _activeMode == DeviceMode.celular ? a.mobile.sizeGb : a.pc.sizeGb;
        final sizeB = _activeMode == DeviceMode.celular ? b.mobile.sizeGb : b.pc.sizeGb;
        return sizeA.compareTo(sizeB);
      });
    final topTwoLight = sortedLight.take(2).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.sports_esports_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Text(
                'GameSense',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: AppColors.textMain,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          const Text(
            'Descubra quais jogos rodam no seu aparelho',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.6,
              color: AppColors.textMain,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Lemos o hardware do seu celular ou PC automaticamente, ou você pode simular outro aparelho.',
            style: TextStyle(
              fontSize: 15,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),

          // Card Principal: Alterna entre "Meu Aparelho (Automático)" e "Testar Outro"
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.bgMuted,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      _buildSourceTab('Meu aparelho', false),
                      _buildSourceTab('Testar outro', true),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                if (!_isTestingOtherDevice)
                  _buildAutoDetectedCardContent()
                else
                  _buildManualSimulatorContent(),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Jogos leves para começar',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: AppColors.textMain,
                ),
              ),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _perfFilter = 'Todos';
                    _navIndex = 1;
                  });
                },
                child: const Text(
                  'Ver todos',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(child: _buildVerticalGameCard(topTwoLight[0])),
              const SizedBox(width: 12),
              Expanded(child: _buildVerticalGameCard(topTwoLight[1])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSourceTab(String label, bool isOther) {
    final isSelected = _isTestingOtherDevice == isOther;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isTestingOtherDevice = isOther;
            _showPhoneSuggestions = false;
            _showCpuSuggestions = false;
            _showGpuSuggestions = false;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0x0F14151A),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONTEÚDO 1: HARDWARE DETECTADO AUTOMATICAMENTE COM FICHA TÉCNICA COMPLETA
  // ---------------------------------------------------------------------------
  Widget _buildAutoDetectedCardContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Cabeçalho do dispositivo detectado
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x333B38C9)),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  _autoMode == DeviceMode.celular ? Icons.smartphone_rounded : Icons.computer_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF16A34A),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'Identificado automaticamente',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _autoDeviceTitle,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textMain,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Ficha detalhada: Processador (Ryzen/Intel), Núcleos Físicos/Lógicos, RAM e GPU (Integrada/Dedicada)
        _buildHardwareSpecRow(
          icon: Icons.memory_rounded,
          label: 'Processador ($_autoCpuBrand)',
          value: _autoCpuModel,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildHardwareSpecRow(
                icon: Icons.developer_board_rounded,
                label: 'Núcleos',
                value: _autoCoresLabel,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildHardwareSpecRow(
                icon: Icons.sd_storage_outlined,
                label: 'Memória RAM',
                value: _autoRamLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildHardwareSpecRow(
          icon: Icons.videogame_asset_outlined,
          label: 'Placa de vídeo (opcional)',
          value: _autoGpuModel,
          badgeText: _autoGpuType,
          isDedicated: _autoGpuType == 'Dedicada',
        ),

        if (_autoBrowserNote != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.yellowBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _autoBrowserNote!,
              style: const TextStyle(fontSize: 12, height: 1.35, color: AppColors.yellowText),
            ),
          ),
        ],

        const SizedBox(height: 14),

        // Ações rápidas
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: _detectCurrentDeviceHardware,
              child: Row(
                children: [
                  const Icon(Icons.refresh_rounded, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    _isDetecting ? 'Detectando...' : 'Atualizar leitura',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _isTestingOtherDevice = true),
              child: const Text(
                'Testar outro PC/celular →',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              setState(() {
                _perfFilter = 'Todos';
                _navIndex = 1;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Ver jogos compatíveis',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHardwareSpecRow({
    required IconData icon,
    required String label,
    required String value,
    String? badgeText,
    bool isDedicated = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgApp,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMain,
                  ),
                ),
              ],
            ),
          ),
          if (badgeText != null) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: isDedicated ? AppColors.greenBg : AppColors.bgMuted,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                badgeText,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDedicated ? AppColors.greenText : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONTEÚDO 2: TESTAR OUTRO CELULAR OU PC (SIMULAÇÃO MANUAL)
  // ---------------------------------------------------------------------------
  Widget _buildManualSimulatorContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.bgApp,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              _buildDeviceSubTab('PC', DeviceMode.pc),
              _buildDeviceSubTab('Celular', DeviceMode.celular),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (_customMode == DeviceMode.celular)
          _buildMobileForm()
        else
          _buildPcForm(),
      ],
    );
  }

  Widget _buildDeviceSubTab(String label, DeviceMode targetMode) {
    final isSelected = _customMode == targetMode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _customMode = targetMode;
            _showPhoneSuggestions = false;
            _showCpuSuggestions = false;
            _showGpuSuggestions = false;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FORMULÁRIO PARA SIMULAR OUTRO CELULAR
  // ---------------------------------------------------------------------------
  Widget _buildMobileForm() {
    final query = _phoneController.text.trim().toLowerCase();
    final filteredPhones = query.isEmpty
        ? kPhoneDatabase.take(6).toList()
        : kPhoneDatabase.where((p) => p.name.toLowerCase().contains(query)).take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Modelo do celular para testar',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _phoneController,
          onTap: () => setState(() => _showPhoneSuggestions = true),
          onChanged: (val) {
            setState(() {
              _customPhoneModel = val.trim().isEmpty ? 'Outro celular' : val.trim();
              _showPhoneSuggestions = true;
            });
          },
          decoration: InputDecoration(
            hintText: 'Digite marca e modelo',
            hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14.5),
            prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
            suffixIcon: _phoneController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      setState(() {
                        _phoneController.clear();
                        _customPhoneModel = 'Outro celular';
                        _showPhoneSuggestions = true;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.borderInput),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),

        if (_showPhoneSuggestions && filteredPhones.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: filteredPhones.map((phone) {
                return InkWell(
                  onTap: () {
                    setState(() {
                      _customPhoneModel = phone.name;
                      _customPhoneRam = phone.ram;
                      _customPhoneTier = phone.tier;
                      _phoneController.text = phone.name;
                      _showPhoneSuggestions = false;
                    });
                    FocusScope.of(context).unfocus();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            phone.name,
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.bgMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${phone.ram} GB RAM',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

        const SizedBox(height: 14),
        const Text(
          'Memória RAM',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [2, 3, 4, 6, 8, 12].map((ram) {
            final isSelected = _customPhoneRam == ram;
            return ChoiceChip(
              label: Text(ram == 12 ? '12 GB+' : '$ram GB'),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) {
                setState(() {
                  _customPhoneRam = ram;
                  _customPhoneTier = ram <= 2 ? 1 : (ram <= 4 ? 2 : 3);
                });
              },
              selectedColor: AppColors.primarySoft,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : AppColors.textMain,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.borderInput,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),

        GestureDetector(
          onTap: () => setState(() => _showMobileExtra = !_showMobileExtra),
          child: RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondary),
              children: [
                TextSpan(text: 'Não achou o modelo? '),
                TextSpan(
                  text: 'Ajuste processador e armazenamento.',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_showMobileExtra)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgApp,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Nível do processador', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    _buildMiniOptionChip('Básico', _customPhoneTier == 1, () => setState(() => _customPhoneTier = 1)),
                    _buildMiniOptionChip(
                        'Intermediário', _customPhoneTier == 2, () => setState(() => _customPhoneTier = 2)),
                    _buildMiniOptionChip('Potente', _customPhoneTier == 3, () => setState(() => _customPhoneTier = 3)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text('Espaço livre', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  children: [
                    _buildMiniOptionChip(
                        'Até 16 GB', _customPhoneStorage == 16, () => setState(() => _customPhoneStorage = 16)),
                    _buildMiniOptionChip(
                        '32 GB', _customPhoneStorage == 32, () => setState(() => _customPhoneStorage = 32)),
                    _buildMiniOptionChip(
                        '64 GB+', _customPhoneStorage == 64, () => setState(() => _customPhoneStorage = 64)),
                  ],
                ),
              ],
            ),
          ),

        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() {
                _showPhoneSuggestions = false;
                _perfFilter = 'Todos';
                _navIndex = 1;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Ver jogos compatíveis',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniOptionChip(String label, bool selected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primarySoft,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.primary : AppColors.textMain,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: selected ? AppColors.primary : AppColors.borderInput),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FORMULÁRIO PARA SIMULAR OUTRO PC (GPU OPCIONAL + INTEGRADA / DEDICADA)
  // ---------------------------------------------------------------------------
  Widget _buildPcForm() {
    final cpuQuery = _cpuController.text.trim().toLowerCase();
    final filteredCpus = cpuQuery.isEmpty
        ? kCpuSuggestions
        : kCpuSuggestions
            .where((c) => c.name.toLowerCase().contains(cpuQuery) || c.description.toLowerCase().contains(cpuQuery))
            .toList();

    final gpuQuery = _gpuController.text.trim().toLowerCase();
    final filteredGpus = gpuQuery.isEmpty
        ? kGpuSuggestions
        : kGpuSuggestions
            .where((g) => g.name.toLowerCase().contains(gpuQuery) || g.description.toLowerCase().contains(gpuQuery))
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Processador (Ryzen ou Intel)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
            ),
            Text(
              'Ex: Ryzen 5, Core i5',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _cpuController,
          onTap: () => setState(() {
            _showCpuSuggestions = true;
            _showGpuSuggestions = false;
          }),
          onChanged: (val) {
            setState(() {
              _customPcCpuName = val.trim();
              _customPcCpuTier = _inferCpuTier(_customPcCpuName);
              _showCpuSuggestions = true;
            });
          },
          decoration: InputDecoration(
            hintText: 'Digite ou toque para escolher',
            hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14),
            prefixIcon: const Icon(Icons.memory_rounded, color: AppColors.textSecondary, size: 20),
            suffixIcon: _cpuController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      setState(() {
                        _cpuController.clear();
                        _customPcCpuName = '';
                        _customPcCpuTier = 2;
                        _showCpuSuggestions = true;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.borderInput),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
        if (_showCpuSuggestions && filteredCpus.isNotEmpty)
          _buildPartSuggestionBox(filteredCpus, (selected) {
            setState(() {
              _customPcCpuName = selected.name;
              _customPcCpuTier = selected.tier;
              _cpuController.text = selected.name;
              _showCpuSuggestions = false;
            });
            FocusScope.of(context).unfocus();
          }),

        const SizedBox(height: 14),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Memória RAM',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
            ),
            Text(
              'Quanto o PC tem',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [4, 8, 16, 32].map((ram) {
            final isSelected = _customPcRam == ram;
            return ChoiceChip(
              label: Text(ram == 32 ? '32 GB+' : '$ram GB'),
              selected: isSelected,
              showCheckmark: false,
              onSelected: (_) => setState(() => _customPcRam = ram),
              selectedColor: AppColors.primarySoft,
              backgroundColor: Colors.white,
              labelStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.primary : AppColors.textMain,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.borderInput,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),

        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Placa de vídeo (Opcional)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
            ),
            Text(
              'Integrada ou Dedicada',
              style: TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _gpuController,
          onTap: () => setState(() {
            _showGpuSuggestions = true;
            _showCpuSuggestions = false;
          }),
          onChanged: (val) {
            setState(() {
              _customPcGpuName = val.trim();
              _customPcGpuTier = _inferGpuTier(_customPcGpuName);
              _showGpuSuggestions = true;
            });
          },
          decoration: InputDecoration(
            hintText: 'Deixe vazio se for vídeo integrado',
            hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14),
            prefixIcon: const Icon(Icons.videogame_asset_outlined, color: AppColors.textSecondary, size: 20),
            suffixIcon: _gpuController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18, color: AppColors.textSecondary),
                    onPressed: () {
                      setState(() {
                        _gpuController.clear();
                        _customPcGpuName = '';
                        _customPcGpuTier = 0;
                        _showGpuSuggestions = true;
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.borderInput),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
        if (_showGpuSuggestions && filteredGpus.isNotEmpty)
          _buildPartSuggestionBox(filteredGpus, (selected) {
            setState(() {
              _customPcGpuName = selected.name;
              _customPcGpuTier = selected.tier;
              _gpuController.text = selected.name;
              _showGpuSuggestions = false;
            });
            FocusScope.of(context).unfocus();
          }),

        const SizedBox(height: 12),

        GestureDetector(
          onTap: () => setState(() => _showPcHelp = !_showPcHelp),
          child: RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.textSecondary),
              children: [
                TextSpan(text: 'Não sabe o nome das peças? '),
                TextSpan(
                  text: 'Veja como descobrir em 10 segundos.',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),

        if (_showPcHelp)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.bgApp,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: const Text(
              'Como ver as peças no Windows:\n'
              '1. Aperte Ctrl + Shift + Esc no teclado.\n'
              '2. Clique na aba Desempenho.\n'
              '3. Clique em CPU (processador e núcleos), Memória (RAM) e GPU (placa de vídeo).',
              style: TextStyle(fontSize: 12.5, height: 1.45, color: AppColors.textMain),
            ),
          ),

        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              setState(() {
                _customPcCpuName =
                    _cpuController.text.trim().isEmpty ? 'Processador padrão' : _cpuController.text.trim();
                _customPcCpuTier = _inferCpuTier(_customPcCpuName);
                final rawGpu = _gpuController.text.trim();
                if (rawGpu.isEmpty) {
                  _customPcGpuName = 'Vídeo integrado';
                  _customPcGpuTier = 0;
                } else {
                  final tipo = _isGpuDedicated(rawGpu) ? 'Dedicada' : 'Integrada';
                  _customPcGpuName = '$rawGpu ($tipo)';
                  _customPcGpuTier = _inferGpuTier(rawGpu);
                }
                _showCpuSuggestions = false;
                _showGpuSuggestions = false;
                _perfFilter = 'Todos';
                _navIndex = 1;
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: const Text(
              'Ver jogos compatíveis',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPartSuggestionBox(
    List<PcPartSuggestion> items,
    void Function(PcPartSuggestion) onSelect,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      constraints: const BoxConstraints(maxHeight: 190),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: items.length,
        separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.borderLight),
        itemBuilder: (_, index) {
          final item = items[index];
          return InkWell(
            onTap: () => onSelect(item),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.description,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ===========================================================================
  // TELA 2: RESULTADOS / BUSCAR
  // ===========================================================================
  Widget _buildResultsScreen() {
    final query = _searchQuery.trim().toLowerCase();

    final filteredGames = kGamesCatalog.where((game) {
      final comp = _evaluateGame(game);
      if (query.isNotEmpty && !game.name.toLowerCase().contains(query)) return false;
      if (_genreFilter != 'Todos' && game.genre != _genreFilter) return false;
      if (_priceFilter == 'Grátis' && !game.isFree) return false;
      if (_priceFilter == 'Pago' && game.isFree) return false;
      if (_perfFilter == 'Alto' && comp.level != CompatLevel.good) return false;
      if (_perfFilter == 'Compatíveis' && comp.level == CompatLevel.bad) return false;
      return true;
    }).toList()
      ..sort((a, b) {
        final sizeA = _activeMode == DeviceMode.celular ? a.mobile.sizeGb : a.pc.sizeGb;
        final sizeB = _activeMode == DeviceMode.celular ? b.mobile.sizeGb : b.pc.sizeGb;
        return sizeA.compareTo(sizeB);
      });

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () => setState(() => _navIndex = 0),
                borderRadius: BorderRadius.circular(12),
                child: const Padding(
                  padding: EdgeInsets.only(top: 2, right: 10, bottom: 4),
                  child: Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: AppColors.textMain),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _activeMode == DeviceMode.celular ? 'Jogos para o seu celular' : 'Jogos para o seu PC',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: AppColors.textMain,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_getDeviceSummary()}${_isTestingOtherDevice ? ' (Simulação)' : ''}',
                      style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _searchGameController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Buscar jogo pelo nome',
              hintStyle: const TextStyle(color: AppColors.textPlaceholder, fontSize: 14.5),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textSecondary, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.borderInput),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  label: _genreFilter == 'Todos' ? 'Gênero' : _genreFilter,
                  isActive: _genreFilter != 'Todos',
                  onTap: () => _openFilterSheet(
                    'Filtrar por gênero',
                    ['Todos', 'Aventura', 'Esportes', 'Sandbox', 'Tiro'],
                    _genreFilter,
                    (v) => setState(() => _genreFilter = v),
                  ),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: _priceFilter == 'Todos' ? 'Preço' : _priceFilter,
                  isActive: _priceFilter != 'Todos',
                  onTap: () => _openFilterSheet(
                    'Filtrar por preço',
                    ['Todos', 'Grátis', 'Pago'],
                    _priceFilter,
                    (v) => setState(() => _priceFilter = v),
                  ),
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Desempenho: $_perfFilter',
                  isActive: true,
                  onTap: () => _openFilterSheet(
                    'Filtrar por desempenho',
                    ['Todos', 'Compatíveis', 'Alto'],
                    _perfFilter,
                    (v) => setState(() => _perfFilter = v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Text(
            '${filteredGames.length} ${filteredGames.length == 1 ? 'jogo encontrado' : 'jogos encontrados'}, dos mais leves aos mais pesados',
            style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),

          if (filteredGames.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Text(
                'Nenhum jogo encontrado com esses filtros.\nToque em Desempenho e selecione "Todos".',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            )
          else
            Column(
              children: filteredGames.map((game) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildHorizontalGameCard(game),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TELA 3: FAVORITOS
  // ===========================================================================
  Widget _buildFavoritesScreen() {
    final favGames = kGamesCatalog.where((g) => _favorites.contains(g.id)).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Seus Favoritos',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textMain),
          ),
          const SizedBox(height: 6),
          Text(
            'Aparelho ativo: ${_getDeviceSummary()}',
            style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          if (favGames.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Text(
                'Você ainda não salvou nenhum jogo.\nToque em qualquer jogo para ver detalhes e favoritar.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            )
          else
            Column(
              children: favGames.map((game) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildHorizontalGameCard(game),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TELA 4: CONTA / MEU APARELHO
  // ===========================================================================
  Widget _buildAccountScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Meu Aparelho',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textMain),
          ),
          const SizedBox(height: 6),
          const Text(
            'Ficha completa do hardware identificado automaticamente ou da simulação atual.',
            style: TextStyle(fontSize: 14.5, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isTestingOtherDevice ? 'MODO SIMULAÇÃO ATIVO' : 'HARDWARE DETECTADO AUTOMATICAMENTE',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isTestingOtherDevice
                      ? (_activeMode == DeviceMode.celular ? _activePhoneModel : 'Computador Simulado')
                      : _autoDeviceTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textMain),
                ),
                const SizedBox(height: 12),
                _buildHardwareSpecRow(
                  icon: Icons.memory_rounded,
                  label: 'Processador ($_autoCpuBrand)',
                  value: _autoCpuModel,
                ),
                const SizedBox(height: 8),
                _buildHardwareSpecRow(
                  icon: Icons.developer_board_rounded,
                  label: 'Núcleos e RAM',
                  value: '$_autoCoresLabel · $_autoRamLabel',
                ),
                const SizedBox(height: 8),
                _buildHardwareSpecRow(
                  icon: Icons.videogame_asset_outlined,
                  label: 'Placa de vídeo',
                  value: _autoGpuModel,
                  badgeText: _autoGpuType,
                  isDedicated: _autoGpuType == 'Dedicada',
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() => _isTestingOtherDevice = false);
                      _detectCurrentDeviceHardware();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'Usar meu aparelho automático',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _isTestingOtherDevice = true;
                        _navIndex = 0;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary, width: 1.5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'Testar outro celular ou PC',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // COMPONENTES VISUAIS REUTILIZÁVEIS
  // ===========================================================================
  Widget _buildVerticalGameCard(GameItem game) {
    final comp = _evaluateGame(game);
    final spec = _activeMode == DeviceMode.celular ? game.mobile : game.pc;

    return GestureDetector(
      onTap: () => _openGameDetailSheet(game),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.25,
              child: Container(
                decoration: BoxDecoration(
                  color: game.bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  game.letter,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: game.letterColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              game.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textMain),
            ),
            const SizedBox(height: 3),
            Text(
              '${game.genre} · ${_getPriceLabel(game)} · ${spec.sizeLabel}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 10),
            _buildStatusBadge(comp),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalGameCard(GameItem game) {
    final comp = _evaluateGame(game);
    final spec = _activeMode == DeviceMode.celular ? game.mobile : game.pc;

    return GestureDetector(
      onTap: () => _openGameDetailSheet(game),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: game.bgColor,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                game.letter,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: game.letterColor,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textMain),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${game.genre} · ${_getPriceLabel(game)} · ${spec.sizeLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 7),
                  _buildStatusBadge(comp),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 18, color: AppColors.textMain),
                const SizedBox(width: 3),
                Text(
                  game.rating,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textMain),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(CompatibilityResult comp) {
    Color bg;
    Color fg;
    switch (comp.level) {
      case CompatLevel.good:
        bg = AppColors.greenBg;
        fg = AppColors.greenText;
        break;
      case CompatLevel.warn:
        bg = AppColors.yellowBg;
        fg = AppColors.yellowText;
        break;
      case CompatLevel.bad:
        bg = AppColors.redBg;
        fg = AppColors.redText;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        comp.label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primarySoft : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive ? AppColors.primary : AppColors.borderInput,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: isActive ? AppColors.primary : AppColors.textMain,
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: isActive ? AppColors.primary : AppColors.textMain,
            ),
          ],
        ),
      ),
    );
  }

  void _openFilterSheet(
    String title,
    List<String> options,
    String currentVal,
    void Function(String) onSelect,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderInput,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textMain),
              ),
              const SizedBox(height: 14),
              ...options.map((opt) {
                final selected = opt == currentVal;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () {
                      onSelect(opt);
                      Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primarySoft : AppColors.bgApp,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected ? AppColors.primary : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            opt,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: selected ? AppColors.primary : AppColors.textMain,
                            ),
                          ),
                          if (selected)
                            const Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _openGameDetailSheet(GameItem game) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final comp = _evaluateGame(game);
            final spec = _activeMode == DeviceMode.celular ? game.mobile : game.pc;
            final isFav = _favorites.contains(game.id);

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderInput,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: game.bgColor,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          game.letter,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: game.letterColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              game.name,
                              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${game.genre} · ${_getPriceLabel(game)} · ★ ${game.rating}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 6),
                            _buildStatusBadge(comp),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.bgApp,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Análise para ${_getDeviceSummary()}:',
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          comp.reason,
                          style: const TextStyle(fontSize: 13.5, height: 1.4),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          spec.note,
                          style: const TextStyle(fontSize: 12.5, height: 1.4, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _buildReqBox('RAM Mínima', '${spec.minRam} GB de RAM')),
                      const SizedBox(width: 8),
                      Expanded(child: _buildReqBox('RAM Recomendada', '${spec.recRam} GB de RAM')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _buildReqBox('Tamanho', spec.sizeLabel)),
                      const SizedBox(width: 8),
                      Expanded(child: _buildReqBox('Exigência', spec.reqSummary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(() {
                          if (isFav) {
                            _favorites.remove(game.id);
                          } else {
                            _favorites.add(game.id);
                          }
                        });
                        setModalState(() {});
                      },
                      icon: Icon(
                        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: AppColors.primary,
                      ),
                      label: Text(
                        isFav ? 'Salvo nos Favoritos' : 'Salvar nos Favoritos',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isFav ? AppColors.primarySoft : Colors.white,
                        side: const BorderSide(color: AppColors.primary, width: 1.5),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildReqBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.bgApp,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textMain),
          ),
        ],
      ),
    );
  }
}