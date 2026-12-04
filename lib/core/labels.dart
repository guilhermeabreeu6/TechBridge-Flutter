import 'package:techbridge_ds/techbridge_ds.dart';

import '../data/models/interest.dart';
import '../data/models/residue.dart';
import '../data/services/api_exception.dart';

/// Rótulos pt-BR e mapeamento de status → tom do Design System.
abstract final class Labels {
  static const materials = <String, String>{
    'metal': 'Metal',
    'steel': 'Aço',
    'aluminum': 'Alumínio',
    'copper': 'Cobre',
    'plastic': 'Plástico',
    'paper': 'Papel',
    'cardboard': 'Papelão',
    'glass': 'Vidro',
    'wood': 'Madeira',
    'textile': 'Têxtil',
    'rubber': 'Borracha',
    'other': 'Outro',
  };

  static const units = <String, String>{
    'kg': 'kg',
    't': 't',
    'm3': 'm³',
    'un': 'un',
    'L': 'L',
  };

  static String material(String key) => materials[key] ?? key;
  static String unit(String key) => units[key] ?? key;

  static String residueStatus(ResidueStatus s) => switch (s) {
        ResidueStatus.available => 'Disponível',
        ResidueStatus.reserved => 'Reservado',
        ResidueStatus.sold => 'Vendido',
        ResidueStatus.inactive => 'Inativo',
      };

  static TBStatusTone residueTone(ResidueStatus s) => switch (s) {
        ResidueStatus.available => TBStatusTone.success,
        ResidueStatus.reserved => TBStatusTone.warning,
        ResidueStatus.sold => TBStatusTone.info,
        ResidueStatus.inactive => TBStatusTone.neutral,
      };

  static String interestStatus(InterestStatus s) => switch (s) {
        InterestStatus.pending => 'Pendente',
        InterestStatus.accepted => 'Aceito',
        InterestStatus.rejected => 'Recusado',
        InterestStatus.cancelled => 'Cancelado',
        InterestStatus.completed => 'Concluído',
      };

  static TBStatusTone interestTone(InterestStatus s) => switch (s) {
        InterestStatus.pending => TBStatusTone.warning,
        InterestStatus.accepted => TBStatusTone.success,
        InterestStatus.rejected || InterestStatus.cancelled => TBStatusTone.danger,
        InterestStatus.completed => TBStatusTone.eco,
      };

  /// Traduz erros da API (detail em inglês) para mensagens amigáveis.
  static String error(Object e) {
    if (e is! ApiException) return 'Erro inesperado. Tente novamente.';
    const map = {
      'Invalid email or password.': 'E-mail ou senha inválidos.',
      'Email already registered.': 'E-mail já cadastrado.',
      'This residue is not available.': 'Este resíduo não está mais disponível.',
      'You cannot show interest in your own residue.': 'Você não pode demonstrar interesse no próprio resíduo.',
      'You already have a pending interest for this residue.': 'Você já tem um interesse pendente neste resíduo.',
      'Residue is no longer available.': 'O resíduo não está mais disponível.',
      'Accepted interests cannot be cancelled.': 'Interesses aceitos não podem ser cancelados.',
      'Residues with transactions cannot be deleted.': 'Resíduos com transações não podem ser excluídos.',
      'Validation error.': 'Verifique os campos informados.',
      'Could not validate credentials.': 'Sessão expirada. Entre novamente.',
      'Residue not found.': 'Resíduo não encontrado.',
      'Interest not found.': 'Interesse não encontrado.',
      'Not Found': 'Recurso não encontrado.',
      'Only pending interests can be updated.': 'Este interesse já foi respondido.',
      'Only accepted interests can be completed.': 'Só interesses aceitos podem ser concluídos.',
      'Only reserved residues can be marked as sold.': 'Só resíduos reservados podem ser vendidos.',
      'Transaction already exists for this interest.': 'Esta negociação já foi concluída.',
      'Reserved or sold residues cannot be edited.': 'Resíduos reservados ou vendidos não podem ser editados.',
      'Invalid residue status.': 'Status de resíduo inválido.',
      'Invalid interest status.': 'Status de interesse inválido.',
      'You can only update your own residues.': 'Você só pode alterar seus próprios resíduos.',
      'You can only delete your own residues.': 'Você só pode excluir seus próprios resíduos.',
      'Only the residue owner can accept or reject interests.': 'Apenas o dono do resíduo pode aceitar ou recusar.',
      'Only the interested company can cancel the interest.': 'Apenas quem enviou pode cancelar o interesse.',
      'Only the residue owner can complete this negotiation.': 'Apenas o dono do resíduo pode concluir.',
      'You are not allowed to update this interest.': 'Você não tem permissão para alterar este interesse.',
    };
    return map[e.detail] ?? e.detail;
  }
}
