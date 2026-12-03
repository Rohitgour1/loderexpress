// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../core/utils/custom_button.dart';
import '../../../../../../core/utils/custom_text.dart';

import '../../../../../../l10n/app_localizations.dart';
import '../../../../application/booking_bloc.dart';

class SelectGoodsType extends StatefulWidget {
  final BuildContext cont;
  const SelectGoodsType({super.key, required this.cont});

  @override
  State<SelectGoodsType> createState() => _SelectGoodsTypeState();
}

class _SelectGoodsTypeState extends State<SelectGoodsType> {
  late double _maxWeight;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    _maxWeight =
        double.tryParse(widget.cont.read<BookingBloc>().maxWeight.toString()) ??
            0;
  }

  String? weightValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.pleaseEnterWeight;
    }
    double? weight = double.tryParse(value);
    if (weight == null || weight < 0.1) {
      return AppLocalizations.of(context)!.pleaseEnterValidWeight;
    }

    if (weight > _maxWeight) {
      return '${AppLocalizations.of(context)!.maxAllowedWeight} $_maxWeight';
    }
    return null;
  }

  String? quantityValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.pleaseEnterQuantity;
    }
    int? quantity = int.tryParse(value);
    if (quantity == null || quantity < 1) {
      return AppLocalizations.of(context)!.pleaseEnterValidQuantity;
    }
    return null;
  }

  String? worthValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    double? worth = double.tryParse(value.trim());
    if (worth == null || worth <= 0) {
      return AppLocalizations.of(context)!.pleaseEnterValidPackageValue;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider.value(
      value: widget.cont.read<BookingBloc>(),
      child: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          final bookingBloc = context.read<BookingBloc>();

          // Set default selection to "General Goods" if not already set
          if (bookingBloc.selectedGoodsTypeId == 0) {
            try {
              bookingBloc.selectedGoodsTypeId = bookingBloc.goodsTypeList
                  .firstWhere((element) =>
                      element.goodsTypeName.toLowerCase().contains('gen'))
                  .id;
            } catch (e) {
              debugPrint(e.toString());
            }
          }

          return Form(
            key: _formKey,
            child: Scaffold(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              body: Container(
                width: size.width,
                height: size.height,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: size.width * 0.1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MyText(
                            text: AppLocalizations.of(context)!.selectGoodsType,
                            textStyle: Theme.of(context)
                                .textTheme
                                .titleLarge!
                                .copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColorDark,
                                ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.close,
                                color: Theme.of(context).primaryColorDark),
                          ),
                        ],
                      ),
                    ),
                    Divider(
                        color:
                            Theme.of(context).dividerColor.withOpacity(0.4)),
                    Expanded(
                      child: ListView.builder(
                        itemCount: bookingBloc.goodsTypeList.length,
                        padding: const EdgeInsets.all(16),
                        itemBuilder: (context, index) {
                          final type = bookingBloc.goodsTypeList[index];

                          // Skip if name is 'loose'
                          if (type.goodsTypeName.toLowerCase() == 'loose') {
                            return const SizedBox();
                          }

                          final isSelected =
                              bookingBloc.selectedGoodsTypeId == type.id;

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                bookingBloc.selectedGoodsTypeId = type.id;
                                bookingBloc.add(UpdateEvent());
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? Theme.of(context).primaryColor
                                        : Theme.of(context)
                                            .dividerColor
                                            .withOpacity(0.3),
                                    width: isSelected ? 2 : 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Theme.of(context)
                                          .shadowColor
                                          .withOpacity(0.04),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header row
                                    Row(
                                      children: [
                                        // Left icon
                                        _goodsTypeIcon(context, isSelected),

                                        // Goods type name + description
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              MyText(
                                                text: type.goodsTypeName,
                                                textStyle: Theme.of(context)
                                                    .textTheme
                                                    .bodyMedium!
                                                    .copyWith(
                                                      color: Theme.of(context)
                                                          .primaryColorDark,
                                                      fontWeight: isSelected
                                                          ? FontWeight.w600
                                                          : FontWeight.normal,
                                                    ),
                                              ),
                                              if (isSelected &&
                                                  type.description != null &&
                                                  type.description!
                                                      .isNotEmpty) ...[
                                                const SizedBox(height: 3),
                                                MyText(
                                                  text: type.description!,
                                                  textStyle: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall!
                                                      .copyWith(
                                                        color: Theme.of(context)
                                                            .hintColor,
                                                      ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),

                                        // Checkmark
                                        if (isSelected)
                                          Icon(
                                            Icons.check_circle,
                                            color:
                                                Theme.of(context).primaryColor,
                                            size: 20,
                                          ),
                                      ],
                                    ),

                                    // Input fields shown only for selected goods
                                    if (isSelected) ...[
                                      const SizedBox(height: 14),

                                      Row(
                                        children: [
                                          Expanded(
                                            child: _goodsInputField(context,
                                                label: AppLocalizations.of(context)!.weightInKg,
                                                hint: '750.0',
                                                isReadonly: true,
                                                keyboardType:
                                                    const TextInputType
                                                        .numberWithOptions(
                                                  decimal: true,
                                                ),

                                                controller: widget.cont
                                                    .read<BookingBloc>()
                                                    .weightController,
                                                validator: weightValidator),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: _goodsInputField(context,
                                                label:AppLocalizations.of(context)!.numberOfPackages,
                                                hint: '10',
                                                keyboardType:
                                                    TextInputType.number,
                                                controller: widget.cont
                                                    .read<BookingBloc>()
                                                    .goodsQtyController,
                                                validator: quantityValidator),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 8),

                                      // Worth (declared package value — not ride fare)
                                      _goodsInputField(
                                        context,
                                        label:AppLocalizations.of(context)!.worthInRupeesPackageValue,
                                        hint: 'e.g. 15000',
                                        helperText:
                                            AppLocalizations.of(context)!.goodsPackageValueNotRideFare,
                                        keyboardType: const TextInputType
                                            .numberWithOptions(
                                          decimal: true,
                                        ),
                                        controller: widget.cont
                                            .read<BookingBloc>()
                                            .worthController,
                                        validator: worthValidator,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Theme.of(context).shadowColor.withOpacity(0.06),
                        blurRadius: 10,
                        offset: const Offset(0, -5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Disclaimer — shown only when non-empty (Porter-style info box)
                      //  ...[
                      //   Container(
                      //     width: double.infinity,
                      //     padding: const EdgeInsets.symmetric(
                      //         horizontal: 12, vertical: 10),
                      //     margin: const EdgeInsets.only(bottom: 14),
                      //     decoration: BoxDecoration(
                      //       color: const Color(0xFFFFF8E1),
                      //       borderRadius: BorderRadius.circular(8),
                      //       border: Border.all(
                      //         color: const Color(0xFFFFE082),
                      //         width: 1,
                      //       ),
                      //     ),
                      //     child: Row(
                      //       crossAxisAlignment: CrossAxisAlignment.start,
                      //       children: [
                      //         const Padding(
                      //           padding: EdgeInsets.only(top: 1, right: 8),
                      //           child: Icon(
                      //             Icons.info_outline,
                      //             size: 14,
                      //             color: Color(0xFFF59E0B),
                      //           ),
                      //         ),
                      //         Expanded(
                      //           child: Text(
                      //             bookingBloc.goodsTypeDisclaimer,
                      //             style: Theme.of(context)
                      //                 .textTheme
                      //                 .bodySmall!
                      //                 .copyWith(
                      //                   color: const Color(0xFF78520A),
                      //                   fontSize: 11,
                      //                   height: 1.4,
                      //                 ),
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ],
                      if (bookingBloc.goodsTypeDisclaimer.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Colors.amber.withOpacity(0.08)
                                : const Color(0xFFFFFBEB),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.amber.withOpacity(0.3)
                                  : const Color(0xFFFDE68A),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 16,
                                color: Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.amber.shade300
                                    : const Color(0xFFD97706),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text:
                                            '${AppLocalizations.of(context)!.disclaimer}: ',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.amber.shade200
                                              : const Color(0xFF92400E),
                                          fontSize: 11,
                                        ),
                                      ),
                                      TextSpan(
                                        text: bookingBloc.goodsTypeDisclaimer,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          color: Theme.of(context).brightness ==
                                                  Brightness.dark
                                              ? Colors.amber.shade100
                                                  .withOpacity(0.85)
                                              : const Color(0xFF92400E),
                                          fontSize: 11,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      CustomButton(
                        width: size.width,
                        buttonColor: Theme.of(context).primaryColor,
                        buttonName: AppLocalizations.of(context)!.confirm,
                        onTap: () {
                          if (_formKey.currentState!.validate()) {
                            widget.cont.read<BookingBloc>().add(UpdateEvent());
                            Navigator.pop(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // Returns a coloured icon box for each goods type tile (Porter-style)
  Widget _goodsTypeIcon(BuildContext context, bool isSelected) {
    return Container(
      width: 44,
      height: 44,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: isSelected
            ? Theme.of(context).primaryColor.withOpacity(0.15)
            : (Theme.of(context).brightness == Brightness.dark
                ? Colors.white.withOpacity(0.06)
                : const Color(0xFFF0F2F5)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        size: 22,
        color: isSelected
            ? Theme.of(context).primaryColor
            : Theme.of(context).hintColor,
      ),
    );
  }

  Widget _goodsInputField(BuildContext context,
      {required String label,
      required String hint,
      String? helperText,
      bool isReadonly = false,
      required TextInputType keyboardType,
      required TextEditingController controller,
      required String? Function(String?) validator}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TextFormField(
      keyboardType: keyboardType,
      controller: controller,
      readOnly: isReadonly,
      style: TextStyle(
        fontSize: 13,
        color: Theme.of(context).primaryColorDark,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        helperMaxLines: 2,
        helperStyle: TextStyle(
          color: Theme.of(context).hintColor,
          fontSize: 10,
        ),
        labelStyle: TextStyle(
          color: Theme.of(context).hintColor,
          fontSize: 12,
        ),
        hintStyle: TextStyle(
          color: Theme.of(context).hintColor.withOpacity(0.6),
          fontSize: 13,
        ),
        filled: true,
        fillColor: isDark
            ? Colors.white.withOpacity(0.05)
            : const Color(0xFFF7F9FC),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).primaryColor,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).colorScheme.error,
            width: 1.5,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Theme.of(context).dividerColor.withOpacity(0.15),
            width: 1,
          ),
        ),
      ),
      validator: validator,
    );
  }
}
