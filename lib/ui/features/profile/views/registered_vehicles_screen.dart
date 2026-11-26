import 'package:flutter/material.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:poseidon/core/constants/app_colors.dart';
import 'package:poseidon/core/theme/app_transitions.dart';
import 'package:poseidon/core/theme/app_typography.dart';
import 'package:poseidon/data/mock/mock_user_profile_data.dart';
import 'package:poseidon/data/models/parking_location.dart';
import 'package:poseidon/ui/core/widgets/app_toast.dart';
import 'package:poseidon/ui/core/widgets/loading_dialog.dart';
import 'package:poseidon/ui/core/widgets/login_prompt_sheet.dart';
import 'package:poseidon/ui/core/widgets/poseidon_sub_app_bar.dart';
import 'package:poseidon/ui/core/widgets/vector_illustration.dart';
import 'package:poseidon/ui/core/widgets/vehicle_type_selector.dart';

class RegisteredVehiclesScreen extends StatefulWidget {
  final UserProfileStore? store;

  const RegisteredVehiclesScreen({
    super.key,
    this.store,
  });

  static Route<void> route({UserProfileStore? store}) {
    return AppPageRoute<void>(
      builder: (_) => RegisteredVehiclesScreen(store: store),
    );
  }

  @override
  State<RegisteredVehiclesScreen> createState() =>
      _RegisteredVehiclesScreenState();
}

class _RegisteredVehiclesScreenState extends State<RegisteredVehiclesScreen> {
  UserProfileStore get _store =>
      widget.store ?? MockUserProfileData.sharedStore;

  Future<void> _openVehicleFormSheet({RegisteredVehicle? existing}) async {
    final saved = await showModalBottomSheet<_VehicleFormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => _VehicleFormBottomSheet(
        store: _store,
        existing: existing,
      ),
    );

    if (!mounted || saved == null) return;
    await AppToast.success(
      context,
      title: saved.isEditing ? 'Kendaraan Diperbarui' : 'Kendaraan Ditambahkan',
      message: '${saved.name} (${saved.plate.toUpperCase()}) tersimpan.',
    );
  }

  Future<void> _setPrimaryVehicle(RegisteredVehicle vehicle) async {
    if (vehicle.isPrimary) return;
    await LoadingDialog.run(
      context,
      message: 'Mengatur kendaraan utama...',
      action: () => _store.setPrimaryVehicle(vehicle.id),
    );
    if (!mounted) return;
    await AppToast.success(
      context,
      title: 'Kendaraan Utama Diubah',
      message: '${vehicle.name} kini menjadi kendaraan utamamu.',
    );
  }

  Future<void> _confirmDeleteVehicle(RegisteredVehicle vehicle) async {
    final confirmed = await ActionConfirmSheet.show(
      context,
      title: 'Hapus Kendaraan?',
      description:
          'Kendaraan "${vehicle.name} (${vehicle.plateNumber})" akan dihapus dari daftar kendaraan terdaftar.',
      confirmLabel: 'Ya, Hapus',
      cancelLabel: 'Batal',
      icon: IconsaxPlusBold.trash,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    await LoadingDialog.run(
      context,
      message: 'Menghapus kendaraan...',
      action: () => _store.removeVehicle(vehicle.id),
    );
    if (!mounted) return;
    await AppToast.info(
      context,
      title: 'Kendaraan Dihapus',
      message: '${vehicle.name} telah dihapus dari daftar.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: const PoseidonSubAppBar(title: 'Kendaraan Terdaftar'),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600.0),
            child: ListenableBuilder(
              listenable: _store,
              builder: (context, _) {
                final vehicles = _store.vehicles;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20.0, 8.0, 20.0, 32.0),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    const Text(
                      'Kendaraan Terdaftar',
                      style: AppTypography.pageTitle,
                    ),
                    const SizedBox(height: 18.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'DAFTAR KENDARAAN',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10.0,
                            vertical: 4.0,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: AppColors.subtleCardBorder,
                            ),
                          ),
                          child: Text(
                            '${vehicles.length} Unit',
                            style: const TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10.0),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18.0),
                        border: Border.all(color: AppColors.subtleCardBorder),
                      ),
                      child: vehicles.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Center(
                                child: Text(
                                  'Belum ada kendaraan terdaftar.',
                                  style: TextStyle(
                                    fontSize: 13.0,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              children: [
                                for (int i = 0; i < vehicles.length; i++) ...[
                                  if (i > 0)
                                    const Divider(
                                      height: 1.0,
                                      color: Color(0xFFF3F4F6),
                                      indent: 18.0,
                                      endIndent: 18.0,
                                    ),
                                  _buildVehicleRow(
                                    vehicles[i],
                                    canDelete: vehicles.length > 1,
                                  ),
                                ],
                              ],
                            ),
                    ),
                    const SizedBox(height: 20.0),
                    SizedBox(
                      width: double.infinity,
                      height: 48.0,
                      child: ElevatedButton.icon(
                        key: const Key('add_vehicle_button'),
                        onPressed: () => _openVehicleFormSheet(),
                        icon: const Icon(
                          IconsaxPlusLinear.add,
                          size: 19.0,
                          color: Colors.white,
                        ),
                        label: Text(
                          'Tambah Kendaraan',
                          style: AppTypography.button.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryRed,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.0),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleRow(
    RegisteredVehicle vehicle, {
    required bool canDelete,
  }) {
    final isMotor = vehicle.vehicleType == VehicleType.motor;

    return InkWell(
      borderRadius: BorderRadius.circular(18.0),
      onTap: vehicle.isPrimary ? null : () => _setPrimaryVehicle(vehicle),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 15.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 42.0,
              height: 42.0,
              decoration: BoxDecoration(
                color: vehicle.isPrimary
                    ? AppColors.primaryRedSoft
                    : AppColors.cardSurface,
                borderRadius: BorderRadius.circular(12.0),
              ),
              alignment: Alignment.center,
              child: Icon(
                isMotor ? Icons.two_wheeler_rounded : IconsaxPlusBold.car,
                color: vehicle.isPrimary
                    ? AppColors.primaryRed
                    : AppColors.textPrimary,
                size: 21.0,
              ),
            ),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          vehicle.name,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.cardTitle,
                        ),
                      ),
                      if (vehicle.isPrimary) ...[
                        const SizedBox(width: 8.0),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8.0,
                            vertical: 3.0,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryRedSoft,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Text(
                            'Utama',
                            style: AppTypography.badge.copyWith(
                              fontSize: 10.5,
                              color: AppColors.primaryRed,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6.0),
                  Wrap(
                    spacing: 6.0,
                    runSpacing: 4.0,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7.0,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceGrey,
                          borderRadius: BorderRadius.circular(6.0),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          vehicle.plateNumber,
                          style: AppTypography.badge.copyWith(
                            fontSize: 11.0,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7.0,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          isMotor ? 'Motor' : 'Mobil',
                          style: AppTypography.caption.copyWith(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7.0,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          vehicle.colorLabel,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!vehicle.isPrimary)
              TextButton(
                onPressed: () => _setPrimaryVehicle(vehicle),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  minimumSize: const Size(0, 32.0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Pilih',
                  style: AppTypography.label.copyWith(
                    color: AppColors.primaryRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            IconButton(
              key: ValueKey('edit_vehicle_${vehicle.id}'),
              tooltip: 'Ubah Kendaraan',
              visualDensity: VisualDensity.compact,
              onPressed: () => _openVehicleFormSheet(existing: vehicle),
              icon: const Icon(
                IconsaxPlusBold.edit_2,
                size: 18.0,
                color: AppColors.textSecondary,
              ),
            ),
            if (canDelete)
              IconButton(
                key: ValueKey('delete_vehicle_${vehicle.id}'),
                tooltip: 'Hapus Kendaraan',
                visualDensity: VisualDensity.compact,
                onPressed: () => _confirmDeleteVehicle(vehicle),
                icon: const Icon(
                  IconsaxPlusBold.trash,
                  size: 18.0,
                  color: AppColors.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _VehicleFormResult {
  final bool isEditing;
  final String name;
  final String plate;

  const _VehicleFormResult({
    required this.isEditing,
    required this.name,
    required this.plate,
  });
}

/// Dedicated StatefulWidget for the Vehicle Add/Edit bottom sheet so
/// TextEditingControllers are only disposed AFTER the modal exit animation
/// finishes and all TextFields unmount (fixes `_dependents.isEmpty` assertion).
class _VehicleFormBottomSheet extends StatefulWidget {
  final UserProfileStore store;
  final RegisteredVehicle? existing;

  const _VehicleFormBottomSheet({
    required this.store,
    this.existing,
  });

  @override
  State<_VehicleFormBottomSheet> createState() =>
      _VehicleFormBottomSheetState();
}

class _VehicleFormBottomSheetState extends State<_VehicleFormBottomSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _plateController;
  late final TextEditingController _colorController;
  late VehicleType _selectedType;
  late bool _setPrimary;
  String? _validationError;
  bool _isSaving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _plateController = TextEditingController(
      text: widget.existing?.plateNumber ?? '',
    );
    _colorController = TextEditingController(
      text: widget.existing?.colorLabel ?? '',
    );
    _selectedType = widget.existing?.vehicleType ?? VehicleType.motor;
    _setPrimary = widget.existing?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _plateController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    final plate = _plateController.text.trim();
    if (name.isEmpty || plate.isEmpty) {
      setState(() {
        _validationError = 'Merk & Tipe serta Nomor Polisi wajib diisi.';
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSaving = true;
      _validationError = null;
    });

    try {
      await LoadingDialog.run(
        context,
        message: _isEditing
            ? 'Memperbarui kendaraan...'
            : 'Menambahkan kendaraan...',
        action: () => _isEditing
            ? widget.store.updateVehicle(
                id: widget.existing!.id,
                name: name,
                plateNumber: plate,
                vehicleType: _selectedType,
                colorLabel: _colorController.text,
                setAsPrimary: _setPrimary,
              )
            : widget.store.addVehicle(
                name: name,
                plateNumber: plate,
                vehicleType: _selectedType,
                colorLabel: _colorController.text,
                setAsPrimary: _setPrimary,
              ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(
        _VehicleFormResult(
          isEditing: _isEditing,
          name: name,
          plate: plate,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SheetFloatingCloseButton(
                buttonKey: const Key('vehicle_form_close_button'),
                onTap: () {
                  FocusScope.of(context).unfocus();
                  Navigator.of(context).pop();
                },
              ),
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28.0),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing
                              ? 'Ubah Data Kendaraan'
                              : 'Tambah Kendaraan',
                          style: AppTypography.sheetTitle.copyWith(
                            fontSize: 19.0,
                          ),
                        ),
                        const SizedBox(height: 14.0),
                        if (_validationError != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                              vertical: 8.0,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: Text(
                              _validationError!,
                              style: const TextStyle(
                                fontSize: 12.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.statusRed,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12.0),
                        ],
                        VehicleTypeSelector(
                          selectedType: _selectedType,
                          onTypeChanged: (type) {
                            setState(() => _selectedType = type);
                          },
                        ),
                        const SizedBox(height: 14.0),
                        _buildSheetField(
                          label: 'Merk & Tipe',
                          hint: 'Contoh: Yamaha NMAX 155',
                          controller: _nameController,
                        ),
                        const SizedBox(height: 12.0),
                        Row(
                          children: [
                            Expanded(
                              child: _buildSheetField(
                                label: 'Nomor Polisi',
                                hint: 'D 2025 TLU',
                                controller: _plateController,
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: _buildSheetField(
                                label: 'Warna',
                                hint: 'Hitam',
                                controller: _colorController,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _setPrimary,
                          activeColor: AppColors.primaryRed,
                          title: const Text(
                            'Jadikan kendaraan utama',
                            style: TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          onChanged:
                              (_isEditing && (widget.existing?.isPrimary ?? false))
                              ? null
                              : (val) {
                                  setState(() => _setPrimary = val ?? false);
                                },
                        ),
                        const SizedBox(height: 8.0),
                        SizedBox(
                          width: double.infinity,
                          height: 48.0,
                          child: ElevatedButton(
                            key: const Key('save_vehicle_button'),
                            onPressed: _isSaving ? null : _handleSave,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryRed,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                            child: Text(
                              _isEditing ? 'Simpan Perubahan' : 'Simpan',
                              style: AppTypography.button.copyWith(
                                color: Colors.white,
                              ),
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
      ),
    );
  }

  Widget _buildSheetField({
    required String label,
    required String hint,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 5.0),
        TextField(
          controller: controller,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 11.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.0),
              borderSide: const BorderSide(
                color: AppColors.primaryRed,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
