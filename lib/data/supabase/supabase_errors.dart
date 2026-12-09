import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/errors/app_exception.dart';

/// Traduit une erreur Supabase en [AppException] présentable.
///
/// Les fonctions SQL signalent leurs refus par un message stable
/// (`invitation_not_found`, `forbidden`...) : c'est lui qui est interprété,
/// jamais le texte libre d'une erreur Postgres.
Object mapSupabaseError(Object error) {
  if (error is AppException) return error;
  if (error is SocketException || error is TimeoutException || error is HttpException) {
    return NetworkException(error.toString());
  }
  if (error is PostgrestException) {
    return switch (error.message) {
      'invitation_not_found' => const InvitationIntrouvableException(),
      'invitation_already_used' => const InvitationDejaUtiliseeException(),
      'already_member' => const DejaMembreException(),
      'sign_in_required' => const SignInRequiredException(),
      'forbidden' => const ActionNonAutoriseeException(),
      'names_quota_exceeded' => const NamesQuotaExceededException(),
      'transfer_ownership_required' => const TransfertProprieteRequisException(),
      final code
          when const {
            'shares_required',
            'shares_must_total_one',
            'contact_required',
            'reason_required',
            'changes_required',
            'amount_exceeds_due',
            'declaration_not_pending',
            'turn_already_paid',
            'last_owner',
            'roles_required',
            'invalid_phone',
            'not_a_shop',
            // Marché et achats à crédit.
            'amount_exceeds_remaining',
            'demo_disabled',
            'invalid_amount',
            'invalid_operator',
            'invalid_payment_date',
            'open_orders',
            'order_already_open',
            'order_not_active',
            'order_not_disputed',
            'order_not_found',
            'order_not_paid',
            'order_not_pending',
            'own_shop',
            'payment_declined',
            'payment_not_found',
            'payment_not_pending',
            'payout_account_missing',
            'product_unavailable',
            'proof_required',
            'provider_not_configured',
            'refund_incomplete',
            'release_not_yet_allowed',
            'too_many_open_orders',
            // Lot 2 : conditions, rééchelonnement, pénalités, abandon, tontine.
            'terms_required',
            'abandon_not_allowed',
            'payment_pending',
            'fee_not_due',
            'fee_not_found',
            'invalid_plan',
            'reschedule_not_found',
            'reschedule_not_pending',
            'turn_closed',
            'turn_not_found',
            'pot_empty',
            'payout_pending',
            'payout_not_found',
            'payout_not_pending',
            'payout_account_changed',
            'turn_without_beneficiary',
          }.contains(code) =>
        DonneesInvalidesException(code),
      _ when error.code == '42501' => ActionNonAutoriseeException(error.message),
      _ => DonneesInvalidesException(error.code ?? error.message),
    };
  }
  if (error is StorageException) {
    return error.statusCode == '403'
        ? ActionNonAutoriseeException(error.message)
        : DonneesInvalidesException(error.message);
  }
  return error;
}

/// Exécute [action] en convertissant ses erreurs avec [mapSupabaseError].
Future<T> guardSupabase<T>(Future<T> Function() action) async {
  try {
    return await action();
  } catch (error, stackTrace) {
    Error.throwWithStackTrace(mapSupabaseError(error), stackTrace);
  }
}
