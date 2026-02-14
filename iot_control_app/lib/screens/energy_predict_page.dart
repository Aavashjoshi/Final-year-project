import 'package:flutter/material.dart';
import '../services/ml_service.dart';
import '../ui/neo_ui.dart';
import '../utils/app_popup.dart';

class EnergyPredictPage extends StatefulWidget {
  const EnergyPredictPage({super.key});

  @override
  State<EnergyPredictPage> createState() => _EnergyPredictPageState();
}

class _EnergyPredictPageState extends State<EnergyPredictPage> {
  bool _loading = false;
  String? _error;
  double? _prediction;

  // controllers (user input)
  final _temp = TextEditingController(text: "25");
  final _hum = TextEditingController(text: "40");
  final _sqft = TextEditingController(text: "1500");
  final _occ = TextEditingController(text: "3");
  final _hvac = TextEditingController(text: "1");
  final _light = TextEditingController(text: "1");
  final _dow = TextEditingController(text: "2");
  final _holiday = TextEditingController(text: "0");
  final _hour = TextEditingController(text: "10");
  final _day = TextEditingController(text: "11");
  final _month = TextEditingController(text: "2");
  final _weekend = TextEditingController(text: "0");
  final _timePeriod = TextEditingController(text: "1");

  static const LinearGradient _bgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0EA5E9),
      Color(0xFF6366F1),
      Color(0xFF8B5CF6),
    ],
  );

  @override
  void dispose() {
    _temp.dispose();
    _hum.dispose();
    _sqft.dispose();
    _occ.dispose();
    _hvac.dispose();
    _light.dispose();
    _dow.dispose();
    _holiday.dispose();
    _hour.dispose();
    _day.dispose();
    _month.dispose();
    _weekend.dispose();
    _timePeriod.dispose();
    super.dispose();
  }

  Future<void> _predict() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _loading = true;
      _error = null;
      _prediction = null;
    });

    try {
      final body = {
        "Temperature": double.parse(_temp.text.trim()),
        "Humidity": double.parse(_hum.text.trim()),
        "SquareFootage": double.parse(_sqft.text.trim()),
        "Occupancy": int.parse(_occ.text.trim()),
        "HVACUsage": int.parse(_hvac.text.trim()),
        "LightingUsage": int.parse(_light.text.trim()),
        "DayOfWeek": int.parse(_dow.text.trim()),
        "Holiday": int.parse(_holiday.text.trim()),
        "Hour": int.parse(_hour.text.trim()),
        "Day": int.parse(_day.text.trim()),
        "Month": int.parse(_month.text.trim()),
        "WeekendLabel": int.parse(_weekend.text.trim()),
        "TimePeriodLabel": int.parse(_timePeriod.text.trim()),
      };

      final pred = await MlService.predictEnergy(body);
      if (!mounted) return;

      setState(() => _prediction = pred);
      AppPopup.success("Prediction generated ✅");
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
      AppPopup.error("Prediction failed ❌");
    } finally {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  // ✅ Glass card helper
  Widget _glassCard({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
    bool glow = false,
    Color glowColor = Colors.white,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.86),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withOpacity(0.40)),
        boxShadow: [
          BoxShadow(
            blurRadius: 24,
            offset: const Offset(0, 12),
            color: Colors.black.withOpacity(0.14),
          ),
          if (glow)
            BoxShadow(
              blurRadius: 36,
              spreadRadius: 2,
              offset: const Offset(0, 12),
              color: glowColor.withOpacity(0.35),
            ),
        ],
      ),
      child: child,
    );
  }

  Widget _field(String label, TextEditingController c,
      {String? hint, IconData? icon}) {
    return TextField(
      controller: c,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon ?? Icons.edit_rounded),
      ),
    );
  }

  Widget _sectionTitle(String t, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 8),
        Text(
          t,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: _bgGradient),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ✅ Header
            NeoAnimatedPage(
              child: _glassCard(
                child: Row(
                  children: [
                    const NeoHeaderIcon(
                      icon: Icons.bolt_rounded,
                      bg: Color(0xFFFFF3C7),
                      fg: Color(0xFFE0A800),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Energy Prediction",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w900),
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Enter values and predict energy consumption using ML.",
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ✅ Input card (full width, mobile-friendly)
            NeoAnimatedPage(
              child: _glassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sectionTitle("Environment", Icons.thermostat_rounded),
                    const SizedBox(height: 10),
                    _field("Temperature", _temp,
                        hint: "°C", icon: Icons.thermostat_rounded),
                    const SizedBox(height: 12),
                    _field("Humidity", _hum,
                        hint: "%", icon: Icons.water_drop_rounded),

                    const SizedBox(height: 16),
                    _sectionTitle("Home Usage", Icons.home_rounded),
                    const SizedBox(height: 10),
                    _field("SquareFootage", _sqft,
                        icon: Icons.square_foot_rounded),
                    const SizedBox(height: 12),
                    _field("Occupancy", _occ, icon: Icons.people_alt_rounded),
                    const SizedBox(height: 12),
                    _field("HVACUsage", _hvac,
                        hint: "0/1", icon: Icons.ac_unit_rounded),
                    const SizedBox(height: 12),
                    _field("LightingUsage", _light,
                        hint: "0/1", icon: Icons.lightbulb_rounded),

                    const SizedBox(height: 16),
                    _sectionTitle("Date & Time", Icons.calendar_month_rounded),
                    const SizedBox(height: 10),
                    _field("DayOfWeek", _dow,
                        hint: "1-7", icon: Icons.calendar_today_rounded),
                    const SizedBox(height: 12),
                    _field("Holiday", _holiday,
                        hint: "0/1", icon: Icons.celebration_rounded),
                    const SizedBox(height: 12),
                    _field("Hour", _hour,
                        hint: "0-23", icon: Icons.schedule_rounded),
                    const SizedBox(height: 12),
                    _field("Day", _day,
                        hint: "1-31", icon: Icons.date_range_rounded),
                    const SizedBox(height: 12),
                    _field("Month", _month,
                        hint: "1-12", icon: Icons.calendar_view_month_rounded),
                    const SizedBox(height: 12),
                    _field("WeekendLabel", _weekend,
                        hint: "0/1", icon: Icons.weekend_rounded),
                    const SizedBox(height: 12),
                    _field("TimePeriodLabel", _timePeriod,
                        hint: "1-4", icon: Icons.timelapse_rounded),

                    const SizedBox(height: 16),

                    NeoPrimaryButton(
                      text: _loading ? "Predicting..." : "Predict Energy",
                      loading: _loading,
                      onPressed: _predict,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ✅ Result card (glow) — with "kWh" and removed last line ✅
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _prediction == null
                  ? const SizedBox.shrink()
                  : NeoAnimatedPage(
                      child: _glassCard(
                        glow: true,
                        glowColor: const Color(0xFFE0A800),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            const Text(
                              "Predicted Energy Consumption",
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "${_prediction!.toStringAsFixed(2)} kWh",
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),

            // ✅ Error card
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: NeoAnimatedPage(
                  child: _glassCard(
                    glow: true,
                    glowColor: Colors.redAccent,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(Icons.error_rounded,
                            color: Colors.redAccent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
