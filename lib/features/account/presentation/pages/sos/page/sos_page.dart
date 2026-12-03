// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/core/utils/custom_appbar.dart';
import 'package:restart_tagxi/core/utils/custom_button.dart';
import 'package:restart_tagxi/core/utils/custom_text.dart';
import 'package:restart_tagxi/features/account/presentation/pages/sos/page/sos_detail_widget.dart';
import 'package:restart_tagxi/features/account/presentation/pages/sos/widget/pick_contact.dart';
import 'package:restart_tagxi/features/account/presentation/pages/sos/widget/sos_card_shimmer.dart';
import 'package:restart_tagxi/features/auth/presentation/widgets/select_country_widget.dart';
import 'package:restart_tagxi/features/home/domain/models/contact_model.dart';
import 'package:restart_tagxi/features/account/application/acc_bloc.dart';
import 'package:restart_tagxi/features/auth/application/auth_bloc.dart';
import 'package:restart_tagxi/l10n/app_localizations.dart';
import '../../../../../../common/common.dart';

class SosPage extends StatelessWidget {
  static const String routeName = '/sosPage';
  final SOSPageArguments arg;

  const SosPage({super.key, required this.arg});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return BlocProvider(
      create: (context) => AccBloc()..add(SosInitEvent(arg: arg)),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) {
          if (state is SelectContactDetailsState) {
            final accBloc = context.read<AccBloc>();
            showModalBottomSheet(
              context: context,
              isDismissible: true,
              enableDrag: true,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) {
                return BlocProvider.value(
                  value: accBloc,
                  child: const PickContact(),
                );
              },
            );
          }
        },
        child: BlocBuilder<AccBloc, AccState>(builder: (context, state) {
          final accBloc = context.watch<AccBloc>();
          return Scaffold(
              appBar: CustomAppBar(
                title: AppLocalizations.of(context)!.sos,
                automaticallyImplyLeading: true,
                onBackTap: () {
                  Navigator.pop(context, accBloc.sosdata);
                },
              ),
              body: SafeArea(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (accBloc.isSosLoading)
                        ListView.builder(
                          itemCount: 6,
                          shrinkWrap: true,
                          physics: const ClampingScrollPhysics(),
                          itemBuilder: (context, index) {
                            return SosShimmerLoading(size: size);
                          },
                        ),
                      if (!accBloc.isSosLoading)
                        SosDetailWidget(
                            sosdata: accBloc.sosdata, cont: context),
                    ],
                  ),
                ),
              ),
              bottomNavigationBar: (accBloc.sosdata.length <= 5 &&
                      accBloc.sosdata.isNotEmpty &&
                      accBloc.sosdata
                          .where((contact) => contact.userType != 'admin')
                          .toList()
                          .isNotEmpty)
                  ? SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 15),
                            child: CustomButton(
                                buttonName:
                                    AppLocalizations.of(context)!.addContact,
                                width: size.width,
                                isLoader: accBloc.isLoading,
                                onTap: () {
                                  context.read<AccBloc>().selectedContact =
                                      ContactsModel(name: '', number: '');
                                  context
                                      .read<AccBloc>()
                                      .add(SelectContactDetailsEvent());
                                }),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: size.width * 0.08),
                            child: SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: CustomButton(
                                width: double.infinity,
                                buttonColor: AppColors.white,
                                textColor: Theme.of(context).primaryColor,
                                border: Border.all(color: AppColors.white),
                                buttonName:
                                    AppLocalizations.of(context)!.addManually,
                                onTap: () {
                                  showAddManuallyBottomSheet(context);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : null);
        }),
      ),
    );
  }
}

void showAddManuallyBottomSheet(BuildContext context) {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final accBloc = context.read<AccBloc>();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
    ),
    builder: (BuildContext sheetContext) {
      return BlocProvider(
        create: (_) => AuthBloc()
          ..add(GetDirectionEvent())
          ..add(CountryGetEvent())
          ..add(GetCommonModuleEvent()),
        child: Builder(
          builder: (bottomContext) {
            String? nameError;
            String? phoneError;

            return StatefulBuilder(
              builder: (ctx, setState) {
                return Container(
                  height: MediaQuery.of(sheetContext).size.height,
                  color: Theme.of(sheetContext).scaffoldBackgroundColor,
                  child: Column(
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(sheetContext).cardColor,
                          border: Border(
                            bottom: BorderSide(
                                color: Theme.of(sheetContext).dividerColor),
                          ),
                        ),
                        child: SafeArea(
                          bottom: false,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              MyText(
                                text: AppLocalizations.of(sheetContext)!
                                    .addContact,
                                textStyle: Theme.of(sheetContext)
                                    .textTheme
                                    .titleLarge!
                                    .copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 18,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // Form Content
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // First Name TextField
                              TextField(
                                controller: firstNameController,
                                decoration: InputDecoration(
                                  hintText: AppLocalizations.of(sheetContext)!
                                      .firstName,
                                  hintStyle:
                                      TextStyle(color: Colors.grey.shade400),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                              if (nameError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 4.0, left: 4.0),
                                  child: MyText(
                                    text: nameError,
                                    textStyle: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: lastNameController,
                                decoration: InputDecoration(
                                  hintText: AppLocalizations.of(sheetContext)!
                                      .lastName,
                                  hintStyle:
                                      TextStyle(color: Colors.grey.shade400),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Phone Number Row
                              Row(
                                children: [
                                  // Country Code Dropdown (from country API)
                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (ctx, state) {
                                      final auth = ctx.read<AuthBloc>();
                                      return InkWell(
                                        onTap: () {
                                          final countries = auth.countries;
                                          if (countries.isNotEmpty) {
                                            showModalBottomSheet(
                                              context: bottomContext,
                                              isScrollControlled: true,
                                              backgroundColor:
                                                  Theme.of(bottomContext)
                                                      .scaffoldBackgroundColor,
                                              builder: (_) =>
                                                  SelectCountryWidget(
                                                cont: bottomContext,
                                                countries: countries,
                                              ),
                                            );
                                          }
                                        },
                                        borderRadius: BorderRadius.circular(12),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 16),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade50,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              MyText(
                                                text: auth.dialCode,
                                                textStyle: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.grey.shade800,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Colors.grey.shade600,
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 12),
                                  // Phone Number TextField
                                  Expanded(
                                    child: TextField(
                                      controller: phoneController,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                        hintText:
                                            AppLocalizations.of(sheetContext)!
                                                .phoneNumber,
                                        hintStyle: TextStyle(
                                            color: Colors.grey.shade400),
                                        filled: true,
                                        fillColor: Colors.grey.shade50,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          borderSide: BorderSide.none,
                                        ),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (phoneError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      top: 4.0, left: 4.0),
                                  child: MyText(
                                    text: phoneError,
                                    textStyle: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      // Bottom Button
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(sheetContext).cardColor,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(sheetContext)
                                  .shadowColor
                                  .withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: SafeArea(
                          top: false,
                          child: SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: CustomButton(
                              width: double.infinity,
                              borderRadius: 12,
                              buttonColor:Theme.of(context).primaryColor,
                              textColor: AppColors.white,
                              buttonName:
                                  AppLocalizations.of(sheetContext)!.addContact,
                              onTap: () {
                                final firstName =
                                    firstNameController.text.trim();
                                final lastName = lastNameController.text.trim();
                                final name = '$firstName $lastName'.trim();
                                final rawNumber = phoneController.text.trim();

                                setState(() {
                                  nameError = null;
                                  phoneError = null;
                                });

                                if (name.isEmpty) {
                                  setState(() {
                                    nameError =
                                        AppLocalizations.of(sheetContext)!
                                            .nameRequired;
                                  });
                                  return;
                                }

                                final localNumber =
                                    rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
                                if (localNumber.isEmpty) {
                                  setState(() {
                                    phoneError =
                                        AppLocalizations.of(sheetContext)!
                                            .phoneNumberRequired;
                                  });
                                  return;
                                }

                                // Prefix with selected country dial code from AuthBloc
                                final auth = bottomContext.read<AuthBloc>();
                                String dialCode = auth.dialCode;
                                if (!dialCode.startsWith('+')) {
                                  dialCode = '+$dialCode';
                                }
                                final number = '$dialCode$localNumber';

                                accBloc.add(SosLoadingEvent());
                                accBloc.add(AddContactEvent(
                                    name: name, number: number));
                                Navigator.pop(sheetContext);
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      );
    },
  );
}
