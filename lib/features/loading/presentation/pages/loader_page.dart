import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restart_tagxi/features/auth/presentation/pages/login_page.dart';
import '../../../../common/common.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../../../../app/localization.dart';
import '../../../landing/presentation/page/landing_page.dart';
import '../../../language/presentation/page/choose_language_page.dart';
import '../../../../core/services/in_app_update_service.dart';
import '../../application/loader_bloc.dart';

class LoaderPage extends StatefulWidget {
  static const String routeName = '/loaderPage';

  const LoaderPage({super.key});

  @override
  State<LoaderPage> createState() => _LoaderPageState();
}

class _LoaderPageState extends State<LoaderPage> {
  @override
  void initState() {
    super.initState();
    InAppUpdateService().checkForUpdate();
  }
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    print(size);
    return BlocProvider(
      create: (context) => LoaderBloc()..add(LoaderGetLocalDataEvent()),
      child: BlocListener<LoaderBloc, LoaderState>(
        listener: (context, state) {
          if (state is LoaderSuccessState) {
            WidgetsBinding.instance.addPostFrameCallback(
              (timeStamp) {
                Future.delayed(const Duration(seconds: 2), () async {
                  if (state.selectedLanguage.isNotEmpty) {
                    if (!context.mounted) return;
                    final isDark =
                        await AppSharedPreference.getDarkThemeStatus();
                    if (!context.mounted) return;
                    context.read<LocalizationBloc>().add(
                        LocalizationInitialEvent(
                            isDark: isDark,
                            locale: Locale(state.selectedLanguage)));
                    if (!state.loginStatus) {
                      if (!state.landingStatus) {
                        Navigator.pushNamedAndRemoveUntil(
                            context, LandingPage.routeName, (route) => false);
                      } else {
                        // Navigator.pushNamedAndRemoveUntil(
                        //     context, AuthPage.routeName, (route) => false);
                        Navigator.pushNamedAndRemoveUntil(
                            context, LoginPage.routeName, (route) => false);
                      }
                    } else {
                      Navigator.pushNamedAndRemoveUntil(
                          context, HomePage.routeName, (route) => false);
                    }
                  } else {
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      ChooseLanguagePage.routeName,
                      (route) => false,
                      arguments: ChooseLanguageArguments(
                          isInitialLanguageChange: true),
                    );
                  }
                });
              },
            );
          }
        },
        child: BlocBuilder<LoaderBloc, LoaderState>(
          builder: (context, state) {
            return PopScope(
                canPop: false,
                child: Scaffold(
                  // backgroundColor: Theme.of(context).primaryColor,
                  backgroundColor: const Color(0xFF2F58CC),
                  resizeToAvoidBottomInset: false,
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          AppImages.loader,
                          fit: BoxFit.cover,
                          width: size.width ,
                          height: size.height,
                        )
                      ],
                    ),
                  ),
                ));
          },
        ),
      ),
    );
  }
}
