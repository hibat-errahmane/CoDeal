
import 'package:flutter/material.dart';

import '../data/algeria_locations.dart';
import '../theme/app_colors.dart';

class LocationSelector extends StatefulWidget {
  final String? wilaya;
  final String? commune;

  final bool enabled;

  final void Function(
    String? wilaya,
    String? commune,
  ) onChanged;

  const LocationSelector({
    super.key,
    this.wilaya,
    this.commune,
    this.enabled = true,
    required this.onChanged,
  });

  @override
  State<LocationSelector> createState() =>
      _LocationSelectorState();
}

class _LocationSelectorState
    extends State<LocationSelector> {
  final AlgeriaLocations _locations =
      AlgeriaLocations.getInstance();

  bool _isLoading = true;
  String? _errorMessage;

  String? _selectedWilaya;
  String? _selectedCommune;

  @override
  void initState() {
    super.initState();
    _loadLocations();
  }

  @override
  void didUpdateWidget(
    covariant LocationSelector oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (!_isLoading && _locations.isLoaded) {
      if (oldWidget.wilaya != widget.wilaya ||
          oldWidget.commune != widget.commune) {
        _restoreSelection();
      }
    }
  }

  Future<void> _loadLocations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _locations.load();

      if (!mounted) return;

      setState(() {
        _restoreSelection();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _errorMessage =
            'Unable to load locations. Please try again.';
        _isLoading = false;
      });
    }
  }

  void _restoreSelection() {
    final wilayas = _locations.getWilayas();

    _selectedWilaya = wilayas.contains(widget.wilaya)
        ? widget.wilaya
        : null;

    final communes =
        _locations.getCommunes(_selectedWilaya);

    _selectedCommune = communes.contains(widget.commune)
        ? widget.commune
        : null;
  }

  void _changeWilaya(String? value) {
    setState(() {
      _selectedWilaya = value;
      _selectedCommune = null;
    });

    widget.onChanged(
      _selectedWilaya,
      null,
    );
  }

  void _changeCommune(String? value) {
    setState(() {
      _selectedCommune = value;
    });

    widget.onChanged(
      _selectedWilaya,
      _selectedCommune,
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: AppColors.textGrey,
        fontSize: 14,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.5,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.border,
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: AppColors.textDark,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Column(
        children: [
          Text(
            _errorMessage!,
            style: const TextStyle(
              color: Colors.red,
            ),
          ),
          TextButton(
            onPressed: _loadLocations,
            child: const Text('Try again'),
          ),
        ],
      );
    }

    final wilayas = _locations.getWilayas();

    final communes =
        _locations.getCommunes(_selectedWilaya);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel('Wilaya'),

        const SizedBox(height: 8),

        InputDecorator(
          decoration: _decoration('Select your wilaya'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedWilaya,
              isExpanded: true,
              isDense: true,
              hint: const Text('Select your wilaya'),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textGrey,
              ),
              items: wilayas.map((wilaya) {
                return DropdownMenuItem<String>(
                  value: wilaya,
                  child: Text(
                    wilaya,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: widget.enabled
                  ? _changeWilaya
                  : null,
            ),
          ),
        ),

        const SizedBox(height: 16),

        _buildLabel('City / commune'),

        const SizedBox(height: 8),

        InputDecorator(
          decoration: _decoration('Select your commune'),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCommune,
              isExpanded: true,
              isDense: true,
              hint: Text(
                _selectedWilaya == null
                    ? 'Select a wilaya first'
                    : 'Select your commune',
              ),
              icon: const Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textGrey,
              ),
              items: communes.map((commune) {
                return DropdownMenuItem<String>(
                  value: commune,
                  child: Text(
                    commune,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: widget.enabled &&
                      _selectedWilaya != null
                  ? _changeCommune
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
