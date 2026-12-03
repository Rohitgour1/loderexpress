// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../common/app_colors.dart';
import '../../../../../../core/utils/custom_appbar.dart';
import '../../../../../../core/utils/custom_loader.dart';
import '../../../../../../core/utils/custom_snack_bar.dart';
import '../../../../../../core/utils/custom_text.dart';
import '../../../../application/acc_bloc.dart';
import '../../../../domain/models/call_request_model.dart';
import '../widgets/call_request_card.dart';
import '../widgets/create_call_request_sheet.dart';
import '../../../../../../l10n/app_localizations.dart';

class CallRequestPage extends StatelessWidget {
  static const String routeName = '/callRequestPage';
  const CallRequestPage({super.key});

  void _openCreateSheet(BuildContext context) {
    final accBloc = context.read<AccBloc>();
    if (accBloc.hasPendingCallRequest) {
      showToast(message: AppLocalizations.of(context)!.pendingCallRequestDesc);
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (cont) {
        return CreateCallRequestSheet(parentContext: context);
      },
    );
  }

  void _showDetailSheet(BuildContext context, CallRequestItem item) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  MyText(
                    text: '${AppLocalizations.of(context)!.requestACall} #${item.id}',
                    textStyle: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(item.status).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: MyText(
                      text: item.statusLabel.isNotEmpty
                          ? item.statusLabel
                          : item.status.toUpperCase(),
                      textStyle: TextStyle(
                        color: _getStatusColor(item.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              _buildDetailRow(AppLocalizations.of(context)!.fullName, item.name.isNotEmpty ? item.name : 'N/A'),
              _buildDetailRow(AppLocalizations.of(context)!.phoneNumber, item.mobile),
              _buildDetailRow(AppLocalizations.of(context)!.requestedAt, item.createdAt),
              if (item.updatedAt.isNotEmpty)
                _buildDetailRow(AppLocalizations.of(context)!.updatedAt, item.updatedAt),
              if (item.note != null && item.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                MyText(
                  text: AppLocalizations.of(context)!.reasonNote,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.dividerColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: MyText(
                    text: item.note!,
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
              if (item.adminNote != null &&
                  item.adminNote!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                MyText(
                  text: AppLocalizations.of(context)!.adminResponse,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.2)),
                  ),
                  child: MyText(
                    text: item.adminNote!,
                    textStyle: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          MyText(
            text: label,
            textStyle: const TextStyle(
              fontSize: 13,
              color: Colors.grey,
            ),
          ),
          MyText(
            text: value,
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'in_progress':
        return Colors.blue;
      case 'completed':
        return AppColors.green;
      case 'cancelled':
        return AppColors.red;
      case 'pending':
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return BlocProvider(
      create: (context) => AccBloc()
        ..add(AccGetUserDetailsEvent())
        ..add(AccGetDirectionEvent())
        ..add(GetCallRequestsEvent(showLoading: true)),
      child: BlocListener<AccBloc, AccState>(
        listener: (context, state) {
          if (state is GetCallRequestsLoadingState) {
            CustomLoader.loader(context);
          } else if (state is GetCallRequestsLoadedState) {
            CustomLoader.dismiss(context);
          } else if (state is GetCallRequestsFailureState) {
            CustomLoader.dismiss(context);
            showToast(message: state.errorMessage);
          }
        },
        child: BlocBuilder<AccBloc, AccState>(
          builder: (context, state) {
            final accBloc = context.read<AccBloc>();
            final hasPending = accBloc.hasPendingCallRequest;
            final requests = accBloc.callRequests;

            return Directionality(
              textDirection: accBloc.textDirection == 'rtl'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: Scaffold(
                appBar: CustomAppBar(
                  title: AppLocalizations.of(context)!.requestACall,
                  automaticallyImplyLeading: true,
                ),
                body: RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<AccBloc>()
                        .add(GetCallRequestsEvent(showLoading: false));
                  },
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    children: [
                      // Pending Banner
                      if (hasPending) ...[
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.orange.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.hourglass_top,
                                color: Colors.orange,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                     MyText(
                                       text: AppLocalizations.of(context)!.pendingCallRequest,
                                       textStyle: const TextStyle(
                                         color: Colors.orange,
                                         fontWeight: FontWeight.bold,
                                         fontSize: 14,
                                       ),
                                     ),
                                     const SizedBox(height: 2),
                                     MyText(
                                       text: AppLocalizations.of(context)!.pendingCallRequestDesc,
                                       textStyle: TextStyle(
                                        color: theme.textTheme.bodyMedium?.color
                                            ?.withOpacity(0.8),
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Top Section: Request a call button / action bar
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.primaryColor.withOpacity(0.08),
                              theme.primaryColor.withOpacity(0.02),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.primaryColor.withOpacity(0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.headset_mic_rounded,
                                color: theme.primaryColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   MyText(
                                     text: AppLocalizations.of(context)!.needHelp,
                                     textStyle: TextStyle(
                                       fontWeight: FontWeight.bold,
                                       fontSize: 15,
                                       color: theme.primaryColorDark,
                                     ),
                                   ),
                                  const SizedBox(height: 2),
                                  MyText(
                                    text: hasPending
                                        ? AppLocalizations.of(context)!.pendingRequestUnderReview
                                        : AppLocalizations.of(context)!.requestAdminCallback,
                                    textStyle: TextStyle(
                                      fontSize: 12,
                                      color: theme.hintColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: hasPending
                                  ? null
                                  : () => _openCreateSheet(context),
                              icon: const Icon(Icons.add, size: 18),
                              label: Text(
                                AppLocalizations.of(context)!.request,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primaryColor,
                                foregroundColor: Colors.white,
                                disabledBackgroundColor:
                                    Colors.grey.withOpacity(0.3),
                                disabledForegroundColor:
                                    Colors.grey.withOpacity(0.8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Section Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          MyText(
                            text: AppLocalizations.of(context)!.myCallRequests,
                            textStyle: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (requests.isNotEmpty)
                            MyText(
                              text: '${requests.length} ${AppLocalizations.of(context)!.total}',
                              textStyle: TextStyle(
                                fontSize: 12,
                                color: theme.hintColor,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Empty state
                      if (requests.isEmpty) ...[
                        SizedBox(height: size.height * 0.08),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.dividerColor.withOpacity(0.08),
                                ),
                                child: Icon(
                                  Icons.phone_callback_rounded,
                                  size: 56,
                                  color: theme.hintColor.withOpacity(0.6),
                                ),
                              ),
                              const SizedBox(height: 16),
                              MyText(
                                text: AppLocalizations.of(context)!.noCallRequestsYet,
                                textStyle:
                                    theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.hintColor,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 32),
                                child: MyText(
                                  text: AppLocalizations.of(context)!.noCallRequestsDesc,
                                  textAlign: TextAlign.center,
                                  textStyle: TextStyle(
                                    fontSize: 13,
                                    color: theme.hintColor.withOpacity(0.7),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              if (!hasPending)
                                OutlinedButton.icon(
                                  onPressed: () => _openCreateSheet(context),
                                  icon: const Icon(Icons.add_call, size: 18),
                                  label: Text(AppLocalizations.of(context)!.requestACall),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: theme.primaryColor,
                                    side:
                                        BorderSide(color: theme.primaryColor),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 10),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ] else ...[
                        // List of requests
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: requests.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final req = requests[index];
                            return CallRequestCard(
                              size: size,
                              request: req,
                              onTap: () => _showDetailSheet(context, req),
                            );
                          },
                        ),
                        const SizedBox(height: 40),
                      ],
                    ],
                  ),
                ),
                floatingActionButton: (!hasPending && requests.isNotEmpty)
                    ? FloatingActionButton.extended(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        onPressed: () => _openCreateSheet(context),
                        icon: const Icon(Icons.add_call),
                        label: Text(AppLocalizations.of(context)!.newRequest),
                      )
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }
}
