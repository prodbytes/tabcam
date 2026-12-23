// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Idioma do dispositivo';

  @override
  String get accountSignIn => 'Entrar';

  @override
  String get accountSignInIntro =>
      'Entre para ler tablaturas, compartilhar e ter seus eventos com backup em todos os dispositivos em que você entrar.';

  @override
  String get accountSignInPremium =>
      'Com a sessão iniciada, o tabs.cam Premium lê suas digitalizações como tablaturas em texto, transcritas na nuvem enquanto sincronizam, e grava você tocando com o Cam.';

  @override
  String get accountSignInWithGoogle => 'Entrar com o Google';

  @override
  String accountRole(String role) {
    return 'Função: $role';
  }

  @override
  String get accountSyncNow => 'Sincronizar agora';

  @override
  String get accountSignOut => 'Sair';

  @override
  String get accountSignOutNote =>
      'Ao sair, seus eventos continuam neste dispositivo.';

  @override
  String get accountChecking => 'Verificando…';

  @override
  String get accountRolePremium => 'Premium';

  @override
  String get accountRoleFree => 'Grátis';

  @override
  String get accountRoleFreeUnchecked => 'Grátis (não foi possível verificar)';

  @override
  String get accountSyncOff => 'Sem sincronização';

  @override
  String get accountSyncing => 'Sincronizando…';

  @override
  String get accountSyncFailed => 'Falha na sincronização';

  @override
  String accountSyncedAt(String time) {
    return 'Sincronizado às $time';
  }

  @override
  String get accountSynced => 'Sincronizado';

  @override
  String accountSyncUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enviados',
      one: '1 enviado',
    );
    return '$_temp0';
  }

  @override
  String accountSyncDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baixados',
      one: '1 baixado',
    );
    return '$_temp0';
  }

  @override
  String accountSyncFailedHttp(String status) {
    return 'Falha na sincronização (HTTP $status)';
  }

  @override
  String accountSyncFailedBecause(String reason) {
    return 'Falha na sincronização: $reason';
  }

  @override
  String get accountSignInAgainToSync => 'Entre novamente para sincronizar';

  @override
  String accountSyncClockOff(int minutes) {
    return 'O relógio deste dispositivo está errado em $minutes min: ajuste a hora certa para sincronizar';
  }

  @override
  String get accountSignInAgain => 'Entre novamente';

  @override
  String get accountPremiumCheckFailed =>
      'Não foi possível verificar o Premium';

  @override
  String get accountPremiumCheckFailedNow =>
      'Não foi possível verificar o Premium agora';

  @override
  String get accountPremiumTitle => 'tabs.cam Premium';

  @override
  String get accountPremiumActive =>
      'As tablaturas em texto e o Cam são seus: suas digitalizações são transcritas na nuvem enquanto sincronizam, e a tablatura em texto aparece sozinha no evento.';

  @override
  String accountPremiumUntil(String date) {
    return 'Premium até $date.';
  }

  @override
  String accountPremiumOffer(String email) {
    return 'Leia suas digitalizações como tablaturas em texto, transcritas automaticamente na nuvem, e grave você tocando com o Cam. US\$ 10 por mês ou US\$ 100 por ano: assine com $email.';
  }

  @override
  String get accountPremiumUpgrade => 'Fazer upgrade';

  @override
  String get accountPremiumVoucher => 'Resgatar um cupom';

  @override
  String get accountPremiumCheckAgain => 'Verificar novamente';

  @override
  String get premiumSignInToSubscribe =>
      'Inicie a sessão e depois assine o tabs.cam Premium no seu perfil.';

  @override
  String get premiumTextFeature =>
      'Texto faz parte do tabs.cam Premium: suas digitalizações lidas como uma tablatura em texto que você pode editar, copiar, verificar, baixar e acompanhar enquanto toca. Com o Premium, elas são transcritas na nuvem enquanto sincronizam, com mais precisão do que no celular.';

  @override
  String get premiumCamFeature =>
      'O Cam faz parte do tabs.cam Premium: grave você tocando com a tablatura sob a câmera, uma linha de cada vez, virada com uma tecla, um pedal ou um aceno de cabeça; reproduza cada take com a tablatura virando como virou.';

  @override
  String get premiumSamplePreview => 'Uma prévia com uma tablatura de exemplo';

  @override
  String get homePremiumBanner =>
      'As tablaturas em texto e o Cam são recursos do tabs.cam Premium.';

  @override
  String eventPremiumTool(String feature) {
    return '$feature: tabs.cam Premium';
  }

  @override
  String accountPremiumCouldntOpen(String url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get accountPeopleCanEdit => 'Pode editar';

  @override
  String get accountPeopleReadOnly => 'Pode ver e adicionar';

  @override
  String get accountSignInToShare => 'Entre para compartilhar';

  @override
  String get accountSignInAgainToShare => 'Entre novamente para compartilhar';

  @override
  String accountShareFailedHttp(String status) {
    return 'Falha ao compartilhar (HTTP $status)';
  }

  @override
  String get accountShareLink => 'Link';

  @override
  String get accountShareLinkNeedsSync =>
      'Requer entrar e sincronizar com a nuvem';

  @override
  String get accountShareLinkDetail =>
      'Abre esta captura no tabs.cam, para você e as pessoas com quem ela é compartilhada';

  @override
  String get accountSharePdf => 'PDF';

  @override
  String get accountSharePdfHidden =>
      'A tablatura em texto e os links (as fotos e digitalizações estão ocultas)';

  @override
  String get accountSharePdfDetail =>
      'Todas as fotos e digitalizações em um PDF, mais a tablatura em texto e os links';

  @override
  String get accountShareText => 'Texto';

  @override
  String get accountShareTextDetail =>
      'A tablatura em texto e os links, como texto simples';

  @override
  String get accountShareTextNone =>
      'Ainda não há tablatura em texto: ela é lida após cada captura';

  @override
  String get accountShareFiles => 'Arquivos';

  @override
  String get accountShareFilesHidden =>
      'Um zip com os vídeos, gravações, PDFs, a tablatura em texto e os links (as fotos e digitalizações estão ocultas)';

  @override
  String get accountShareFilesDetail =>
      'Um zip com tudo: fotos, digitalizações, vídeos, gravações, PDFs, a tablatura em texto e os links';

  @override
  String accountShareFailed(String error) {
    return 'Não foi possível compartilhar: $error';
  }

  @override
  String get accountExportLinks => 'Links';

  @override
  String get accountSignInNotSetUp =>
      'O login não está configurado nesta versão.';

  @override
  String accountGoogleUnavailable(String reason) {
    return 'O login com o Google não está disponível: $reason';
  }

  @override
  String get eventCouldntAdd => 'Não foi possível adicionar';

  @override
  String eventSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count arquivos não são fotos nem vídeos, então não foram adicionados.',
      one: '1 arquivo não é foto nem vídeo, então não foi adicionado.',
    );
    return '$_temp0';
  }

  @override
  String get eventAddedHidden =>
      'Adicionado. As imagens estão ocultas nesta captura.';

  @override
  String get eventUpgrade => 'Assinar';

  @override
  String get eventNotNow => 'Agora não';

  @override
  String get eventNothingToRead =>
      'Nada para ler: adicione uma digitalização, uma foto ou um PDF.';

  @override
  String get eventReadingTab => 'Lendo a tablatura…';

  @override
  String get eventInCloud =>
      'Transcrevendo na nuvem: de 1 a 3 minutos por página. O texto aparece aqui quando terminar, mesmo se você sair.';

  @override
  String get eventNoTab =>
      'Nenhuma tablatura encontrada nas páginas. Digitalize mais perto e com a folha mais plana.';

  @override
  String get eventWriteTab => 'Escreva você mesmo';

  @override
  String get eventCouldntSave => 'Não foi possível salvar';

  @override
  String get eventReadAgain => 'Ler de novo';

  @override
  String get eventRescanTitle => 'Reescanear as páginas?';

  @override
  String get eventRescanBody =>
      'Cada foto e PDF é lido de novo. Se uma tablatura for encontrada, ela substitui o texto atual, mesmo que você o tenha editado; se não, o texto é mantido.';

  @override
  String eventRescanned(String time) {
    return 'Páginas lidas de novo em $time.';
  }

  @override
  String eventRescanKept(String time, String reason) {
    return 'Páginas lidas de novo em $time. $reason O texto foi mantido.';
  }

  @override
  String get eventReadFailed => 'Falha ao ler a tablatura.';

  @override
  String get eventReadUnsupported =>
      'Para ler tablaturas, use o app para Android ou iOS, ou o tabs.cam Premium.';

  @override
  String get eventReadNeedsSignIn =>
      'Para ler tablaturas, você precisa entrar.';

  @override
  String get eventSignIn => 'Entrar';

  @override
  String get eventNoTextYet => 'Ainda não há texto.';

  @override
  String get eventNotReadYet => 'Ainda não lido.';

  @override
  String get eventRead => 'Ler';

  @override
  String get eventKeepOnePage =>
      'Uma captura compartilhada mantém pelo menos um arquivo: só o dono exclui a captura.';

  @override
  String eventDeleteLastFile(String name) {
    return '\"$name\" é o único arquivo dela, então a captura vai junto, para Excluídos na aba Perfil: dá para restaurá-la lá até você apagar de vez.';
  }

  @override
  String get eventRename => 'Renomear';

  @override
  String get eventClone => 'Clonar';

  @override
  String get eventShare => 'Compartilhar';

  @override
  String get eventFiles => 'Arquivos';

  @override
  String eventFilePage(int number) {
    return 'Página $number';
  }

  @override
  String eventFileVideo(int number) {
    return 'Vídeo $number';
  }

  @override
  String eventFilePdf(int number) {
    return 'PDF $number';
  }

  @override
  String eventFileRecording(int number) {
    return 'Gravação $number';
  }

  @override
  String get eventText => 'Texto';

  @override
  String get eventAdd => 'Adicionar';

  @override
  String get eventRotate => 'Girar';

  @override
  String get eventCouldntRotate => 'Não foi possível girar';

  @override
  String get eventDelete => 'Excluir';

  @override
  String get eventDeleteFile => 'Excluir arquivo';

  @override
  String get eventDownload => 'Baixar';

  @override
  String get eventDownloadAll => 'Baixar tudo';

  @override
  String get eventCouldntDownload => 'Não foi possível baixar';

  @override
  String get eventFileMore => 'Mais';

  @override
  String get eventCouldntDelete => 'Não foi possível excluir';

  @override
  String get eventReorder => 'Reordenar';

  @override
  String get eventCouldntReorder => 'Não foi possível reordenar';

  @override
  String get eventViewOriginal => 'Original';

  @override
  String get eventViewScan => 'Digitalizado';

  @override
  String get eventFilterTab => 'Tab';

  @override
  String get eventAddScan => 'Digitalizar páginas';

  @override
  String get eventAddScanDetail => 'Mais páginas de tablatura, com a câmera';

  @override
  String get eventAddLibrary => 'Fotos e vídeos';

  @override
  String get eventAddLibraryDetail => 'Da sua galeria de fotos';

  @override
  String get eventAddFiles => 'Arquivos';

  @override
  String get eventAddFilesDetail => 'Arquivos de imagem, vídeo, áudio e PDF';

  @override
  String get eventAddLink => 'Link';

  @override
  String get eventAddLinkDetail => 'Uma aula, uma gravação, a música online';

  @override
  String eventSharedBy(String owner, String access) {
    return 'Compartilhado por $owner · $access';
  }

  @override
  String get eventReadOnly =>
      'Somente leitura · O que você adicionar vai para a sua cópia';

  @override
  String get eventByLink => 'Aberta pelo link · Somente leitura';

  @override
  String linkTabImporting(String site) {
    return 'Importando a página do $site…';
  }

  @override
  String linkTabImported(String site) {
    return 'A página do $site foi adicionada como PDF, para ler a tablatura.';
  }

  @override
  String linkTabPremium(String site) {
    return 'Link adicionado. Na web, importar a página do $site precisa do tabs.cam Premium.';
  }

  @override
  String linkTabFailed(String site) {
    return 'Link adicionado. Não foi possível importar a página do $site.';
  }

  @override
  String get linkSignIn => 'Entrar';

  @override
  String get linkOpening => 'Abrindo a captura…';

  @override
  String get linkTryAgain => 'Tentar de novo';

  @override
  String get linkUnavailable =>
      'Não foi possível abrir esta captura. O link pode estar errado, o dono pode tê-la apagado ou você pode estar sem conexão.';

  @override
  String eventAddedToCopy(String title) {
    return 'Adicionado à sua cópia, \"$title\"';
  }

  @override
  String eventEditOnCopy(String title) {
    return 'O editor abre na sua cópia, \"$title\"';
  }

  @override
  String eventCamOnCopy(String title) {
    return 'O Cam grava na sua cópia, \"$title\"';
  }

  @override
  String eventClonedAs(String title) {
    return 'Clonado como \"$title\"';
  }

  @override
  String eventCouldntClone(String error) {
    return 'Não foi possível clonar: $error';
  }

  @override
  String get eventName => 'Nome';

  @override
  String get eventStudy => 'Estudo';

  @override
  String get eventStudyHelp => 'Opcional: agrupa capturas relacionadas';

  @override
  String get eventCancel => 'Cancelar';

  @override
  String get eventSave => 'Salvar';

  @override
  String get eventGateReadTabTitle => 'Entre para ler tablaturas';

  @override
  String get eventGateReadTabDetail =>
      'Para transformar uma tablatura em texto, você precisa entrar.';

  @override
  String get eventGateShareTitle => 'Entre para compartilhar';

  @override
  String get eventGateShareDetail => 'Para compartilhar, você precisa entrar.';

  @override
  String eventGateBody(String detail) {
    return '$detail Sem entrar, você ainda pode digitalizar e adicionar às suas capturas; elas ficam neste dispositivo.';
  }

  @override
  String get eventSignInGoogle => 'Entrar com o Google';

  @override
  String get eventNoCamera => 'Nenhuma câmera encontrada.';

  @override
  String get eventCameraNotAllowed =>
      'A câmera não está permitida: deixe o tabs.cam usá-la nas configurações do site no navegador.';

  @override
  String eventCameraFailed(String error) {
    return 'A câmera falhou: $error';
  }

  @override
  String eventCouldntTakePicture(String error) {
    return 'Não foi possível tirar a foto: $error';
  }

  @override
  String eventDiscardPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return 'Descartar $_temp0?';
  }

  @override
  String get eventKeepScanning => 'Continuar';

  @override
  String get eventDiscard => 'Descartar';

  @override
  String get eventScanTitle => 'Digitalizar';

  @override
  String eventPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String get eventFlipCamera => 'Trocar câmera';

  @override
  String get eventCam => 'Câmera';

  @override
  String get camRec => 'Gravar';

  @override
  String get camStop => 'Parar';

  @override
  String get camRecKey => 'Gravar (.)';

  @override
  String get camStopKey => 'Parar · novo take (/ ou ,) · refazer (.)';

  @override
  String get camRedo => 'Refazer';

  @override
  String get camRedoTip =>
      'Refazer (.): descartar este take e gravá-lo de novo do início, primeiro os 2 s de contagem';

  @override
  String get camNewTake => 'Novo take';

  @override
  String get camNewTakeTip =>
      'Novo take (/ ou ,): salvar este take e gravar o próximo do início, primeiro os 2 s de contagem';

  @override
  String get camNewTakeIdleTip =>
      'Novo take (/ ou ,): gravar um take com a música do início, primeiro os 2 s de contagem';

  @override
  String get camMicChoose => 'Microfone';

  @override
  String get camMicLevel =>
      'Nível do microfone: toque para ajustar o volume de entrada';

  @override
  String get camMicGain => 'Volume de entrada';

  @override
  String camMicGainDb(String db) {
    return '$db dB';
  }

  @override
  String get camMicGainReset => 'Redefinir';

  @override
  String get camMicHeading => 'Gravar com';

  @override
  String get camMicDefault => 'Microfone padrão';

  @override
  String get camMicBuiltIn => 'Microfone do celular';

  @override
  String camMicUnnamed(int n) {
    return 'Microfone $n';
  }

  @override
  String camMicFailed(String name) {
    return 'Não foi possível abrir $name: os takes são gravados com o microfone padrão.';
  }

  @override
  String get camPlay => 'Tocar';

  @override
  String get camHideTab => 'Ocultar tablatura';

  @override
  String get camShowTab => 'Mostrar tablatura';

  @override
  String get camAutoPass => 'Passagem automática';

  @override
  String get camAutoPassOn =>
      'Passagem automática ligada: a tablatura passa sozinha onde você a passou na música';

  @override
  String get camAutoPassOff =>
      'Passagem automática desligada: a tablatura passa só quando você a passa, e nenhuma passagem de frase é gravada';

  @override
  String get camPrevious => 'Frase anterior (↑)';

  @override
  String get camNext => 'Próxima frase (↓)';

  @override
  String get camNoTab =>
      'Ainda não há tablatura em texto: leia a tablatura da captura para tocar junto.';

  @override
  String camTake(String time) {
    return 'Take $time';
  }

  @override
  String camSaved(String name) {
    return '$name adicionado à captura';
  }

  @override
  String camCouldntRecord(String error) {
    return 'Não foi possível gravar: $error';
  }

  @override
  String get camTakeDiscarded => 'Take descartado: gravando de novo';

  @override
  String get camConvertingTake =>
      'Salvando o take para tocar em qualquer navegador…';

  @override
  String camTakeNotH264(String reason) {
    return 'O take foi salvo como a câmera o gravou, e alguns navegadores não o reproduzem: $reason';
  }

  @override
  String get camNoSound =>
      'Sem som o take não é gravado: permita o microfone para este site, ou conecte um, e toque em Gravar de novo.';

  @override
  String camTakeNoSound(String reason) {
    return 'O take foi salvo sem o seu som: $reason';
  }

  @override
  String camTakeSoundWarning(String reason) {
    return 'Confira o som do take: $reason';
  }

  @override
  String get camAlong => 'Tocar junto com um arquivo';

  @override
  String get camAlongHide => 'Ocultar os arquivos para tocar junto';

  @override
  String get camAlongTitle => 'Tocar junto';

  @override
  String get camAlongTakes => 'Takes';

  @override
  String get camAlongToday => 'Hoje';

  @override
  String get camAlongYesterday => 'Ontem';

  @override
  String get camAlongPdfs => 'Seguir um PDF';

  @override
  String camAlongDelete(String name) {
    return 'Excluir $name';
  }

  @override
  String camSavedPruned(String name) {
    return '$name adicionado à captura; os takes mais antigos foram para Excluídos';
  }

  @override
  String camAlongKeep(String name) {
    return 'Manter $name: não vai para Excluídos com os takes antigos';
  }

  @override
  String camAlongKept(String name) {
    return '$name mantido: toque para deixá-lo ir com os takes antigos';
  }

  @override
  String get camAlongKeepMenu =>
      'Quantos takes manter: quando novos são salvos, os mais antigos vão para Excluídos; os que você mantém ficam';

  @override
  String camAlongKeepLast(int count) {
    return 'Manter os últimos $count';
  }

  @override
  String get camAlongKeepAll => 'Manter todos';

  @override
  String camAlongKeepLastShort(int count) {
    return 'Últimos $count';
  }

  @override
  String get camAlongKeepAllShort => 'Todos';

  @override
  String camAlongEdit(String name) {
    return 'Editar $name';
  }

  @override
  String get camAlongPdfShow => 'Mostrar o PDF ao lado da câmera';

  @override
  String get camAlongPdfHide => 'Ocultar o PDF';

  @override
  String get camAlongFollow => 'Seguir uma página ou um PDF';

  @override
  String get camAlongPageShow => 'Mostrar a página ao lado';

  @override
  String get camAlongPageHide => 'Ocultar a página';

  @override
  String get camAlongTextShow => 'Mostrar o texto ao lado';

  @override
  String get camAlongTextHide => 'Ocultar o texto';

  @override
  String get camAlongPlay => 'Tocar (espaço)';

  @override
  String get camAlongPause => 'Pausar (espaço)';

  @override
  String get camAlongRestart => 'Voltar ao início (0)';

  @override
  String get camAlongBack => 'Voltar 10 segundos (←)';

  @override
  String get camAlongForward => 'Avançar 10 segundos (→)';

  @override
  String get camAlongCountInOn =>
      'Contagem ligada: 2 segundos de silêncio antes de tocar';

  @override
  String get camAlongCountInOff => 'Contagem desligada: toca na hora';

  @override
  String get camAlongRepeatOn => 'Repetir ligado: recomeça ao terminar';

  @override
  String get camAlongRepeatOff => 'Repetir desligado';

  @override
  String camAlongSection(String start, String end) {
    return 'Trecho $start–$end';
  }

  @override
  String get camAlongSectionStart => 'Começar o trecho aqui';

  @override
  String get camAlongSectionEnd => 'Terminar o trecho aqui';

  @override
  String get camAlongSectionClear => 'Tocar tudo';

  @override
  String get camAlongPhrasesClear =>
      'Limpar as passagens de frase marcadas na barra';

  @override
  String get camAlongSpeed =>
      'Velocidade: mais devagar à esquerda, mais rápido à direita';

  @override
  String get camAlongSpeedNormal => 'Velocidade normal (1×)';

  @override
  String get camAlongSlower => 'Mais devagar (5 % a menos)';

  @override
  String get camAlongFaster => 'Mais rápido (5 % a mais)';

  @override
  String get camAlongStop => 'Parar';

  @override
  String get camHeadsOn =>
      'Gestos de cabeça ligados: acene para cima ou à direita para a próxima linha, para baixo ou à esquerda para a anterior';

  @override
  String get camHeadsOff => 'Gestos de cabeça desligados';

  @override
  String get camNotAllowed =>
      'A câmera ou o microfone não estão permitidos: deixe o tabs.cam usá-los nas configurações.';

  @override
  String get eventDone => 'Concluir';

  @override
  String get eventTakePicture => 'Tirar foto';

  @override
  String get eventChoosePhotos => 'Escolher fotos';

  @override
  String get homeTabHome => 'Início';

  @override
  String get homeTabCapture => 'Capturar';

  @override
  String get homeTabProfile => 'Perfil';

  @override
  String homeSignedInAs(String identity) {
    return 'Conectado como $identity';
  }

  @override
  String get homeLinkNotHere => 'Essa captura não está neste dispositivo.';

  @override
  String get homeLinkSignIn =>
      'Entre (Perfil) para abrir a captura deste link.';

  @override
  String get homeLinkNotShared =>
      'Essa captura não está compartilhada com você. Peça ao dono que a compartilhe com seu e-mail.';

  @override
  String homeSaved(String title, String contents) {
    return '\"$title\" salvo ($contents)';
  }

  @override
  String get homeOpen => 'Abrir';

  @override
  String homeScanFailed(String error) {
    return 'Não foi possível digitalizar: $error';
  }

  @override
  String get scanCameraNotAllowed =>
      'a câmera não está permitida. Deixe o tabs.cam usá-la nas configurações.';

  @override
  String homeAddFailed(String error) {
    return 'Não foi possível adicionar: $error';
  }

  @override
  String homeSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count arquivos não são fotos nem vídeos, então não foram adicionados.',
      one: '1 arquivo não é foto nem vídeo, então não foi adicionado.',
    );
    return '$_temp0';
  }

  @override
  String homePages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '$_temp0';
  }

  @override
  String homeVideos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vídeos',
      one: '1 vídeo',
    );
    return '$_temp0';
  }

  @override
  String homeAudio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gravações',
      one: '1 gravação',
    );
    return '$_temp0';
  }

  @override
  String homePdfs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDFs',
      one: '1 PDF',
    );
    return '$_temp0';
  }

  @override
  String homeLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count links',
      one: '1 link',
    );
    return '$_temp0';
  }

  @override
  String get homeScan => 'Digitalizar';

  @override
  String get homeScanDetail =>
      'Com a câmera: a página é encontrada, endireitada e limpa, e você pode tirar várias seguidas.';

  @override
  String get homeAdd => 'Adicionar';

  @override
  String get homeAddPhotos => 'Fotos e vídeos';

  @override
  String get homeAddPhotosDetail => 'Da sua galeria';

  @override
  String get homeAddFiles => 'Arquivos';

  @override
  String get homeAddFilesDetail => 'Arquivos de imagem e vídeo';

  @override
  String get homeAddLink => 'Link';

  @override
  String get homeAddLinkDetail =>
      'Uma aula, uma base para tocar junto, um vídeo';

  @override
  String get homeAddSearch => 'Buscar';

  @override
  String get homeAddSearchDetail => 'Vídeos, tabs e capturas de uma música';

  @override
  String get homeNoSignIn =>
      'O login não está configurado nesta versão: seus eventos ficam neste dispositivo.';

  @override
  String get homeAbout => 'Sobre';

  @override
  String get homeDevelopmentBuild => '(versão de desenvolvimento)';

  @override
  String get homeAboutDetail =>
      'Digitalize tablaturas de violão, leia-as como texto e compartilhe-as.';

  @override
  String get homeLicenses => 'Licenças';

  @override
  String get homeLibraryMine => 'Minhas capturas';

  @override
  String get homeLibraryMineEmpty =>
      'Ainda não há nada seu: vá em Capturar para adicionar.';

  @override
  String get homeLibraryShared => 'Compartilhado comigo';

  @override
  String get homeSearch => 'Buscar capturas';

  @override
  String get homeSearchClear => 'Limpar busca';

  @override
  String get homeSort => 'Ordenar por';

  @override
  String get homeSortLeastOpened => 'Abertas há mais tempo';

  @override
  String get homeSortRecentlyOpened => 'Abertas recentemente';

  @override
  String get homeSortNewest => 'Mais novas primeiro';

  @override
  String get homeSortOldest => 'Mais antigas primeiro';

  @override
  String get homeSortTitle => 'Título';

  @override
  String get homeSortArtist => 'Artista';

  @override
  String homeSearchNone(String query) {
    return 'Nenhuma captura corresponde a “$query”';
  }

  @override
  String get homeLibraryEmpty => 'Ainda não há tablaturas';

  @override
  String get homeLibraryLoading => 'Carregando suas capturas…';

  @override
  String get homeLibraryLoadFailed => 'Não foi possível carregar suas capturas';

  @override
  String get homeLibraryTryAgain => 'Tentar de novo';

  @override
  String get homeLibraryEmptyDetail =>
      'Vá em Capturar para digitalizar uma tablatura com a câmera (a página é encontrada, endireitada e limpa para você) ou para adicionar fotos, vídeos, arquivos e links.';

  @override
  String homeLibraryRemoveTitle(String title) {
    return 'Remover \"$title\"?';
  }

  @override
  String homeLibraryRemoveBody(String owner) {
    return 'Ele sai da sua biblioteca. $owner continua com ele e pode compartilhá-lo com você de novo.';
  }

  @override
  String get homeLibraryCancel => 'Cancelar';

  @override
  String get homeLibraryRemove => 'Remover';

  @override
  String homeLibraryRemoveFailed(String error) {
    return 'Não foi possível remover: $error';
  }

  @override
  String homeLibraryDeleteTitle(String title) {
    return 'Excluir \"$title\"?';
  }

  @override
  String get homeLibraryDeleteBody =>
      'Ela vai para Excluídos, na aba Perfil, com seus arquivos e a tablatura em texto: dá para restaurá-la lá até você apagar de vez.';

  @override
  String get homeLibraryDelete => 'Excluir';

  @override
  String get homeLibraryImagesHidden => 'imagens ocultas';

  @override
  String get homeLibraryText => 'texto';

  @override
  String homeLibrarySharedBy(String owner) {
    return 'compartilhado por $owner';
  }

  @override
  String get homeLibraryMore => 'Mais';

  @override
  String get homeLibraryRename => 'Renomear';

  @override
  String get homeLibraryShare => 'Compartilhar';

  @override
  String get homeLibraryClone => 'Clonar';

  @override
  String get homeMaintenanceDefault =>
      'Desculpe, o tabs.cam está em manutenção. Tente novamente mais tarde.';

  @override
  String get textViewTabCopied => 'Tablatura copiada';

  @override
  String get textViewPutCursorOnFret =>
      'Coloque o cursor sobre um número de traste';

  @override
  String get textViewFixPremium => 'Corrigir faz parte do tabs.cam Premium';

  @override
  String get textViewUpgrade => 'Assinar';

  @override
  String get textViewFixSignIn => 'Entre novamente para usar Corrigir';

  @override
  String get textViewFixUnavailable => 'Corrigir ainda não está disponível';

  @override
  String get textViewCheckFailed =>
      'Não foi possível verificar online agora. Tente mais tarde.';

  @override
  String get textViewTextChanged =>
      'O texto mudou enquanto isso: toque em Corrigir de novo';

  @override
  String get textViewTabMatches =>
      'A tablatura confere com a encontrada online';

  @override
  String get textViewTabNotFound =>
      'Não foi possível encontrar a tablatura desta música online';

  @override
  String textViewApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correções aplicadas',
      one: '1 correção aplicada',
    );
    return '$_temp0';
  }

  @override
  String get textViewCopy => 'Copiar';

  @override
  String get textViewColumns => 'Colunas';

  @override
  String get textViewColumnsTip =>
      'Colunas: mostrar a tablatura em duas colunas, dividida ao meio';

  @override
  String get textViewColumnsOn => 'Colunas: voltar a uma coluna, para editar';

  @override
  String get textViewNotesTip =>
      'Notas: mostrar a nota de cada casa, pela afinação da corda';

  @override
  String get textViewNotesOn =>
      'Intervalos: mostrar o intervalo de cada nota a partir da tônica do seu acorde, em algarismos romanos';

  @override
  String get textViewIntervalsOn => 'Intervalos: voltar às casas';

  @override
  String get textViewZoomReset => 'Voltar ao tamanho normal';

  @override
  String get textViewFix => 'Corrigir';

  @override
  String get textViewRescan => 'Reescanear';

  @override
  String get textViewRescanTip => 'Ler de novo a tablatura das páginas';

  @override
  String get textViewRescanVerified =>
      'O texto está verificado: desmarque Verificado para reescanear';

  @override
  String get textViewRescanning => 'Digitalizando as páginas de novo…';

  @override
  String get textViewLookingOnline =>
      'Procurando a tablatura da música online…';

  @override
  String get textViewCorrect => 'Verificado';

  @override
  String get textViewMarkedCorrect => 'Verificado: o evento abre no texto';

  @override
  String get textViewMarkCorrect => 'Marcar a leitura como verificada';

  @override
  String get textViewFretDown =>
      'Descer traste (as notas selecionadas, ou o número sob o cursor)';

  @override
  String get textViewFretUp =>
      'Subir traste (as notas selecionadas, ou o número sob o cursor)';

  @override
  String get textViewNoteUp =>
      'Nota uma corda acima (as notas selecionadas, ou a do cursor; dá a volta)';

  @override
  String get textViewNoteDown =>
      'Nota uma corda abaixo (as notas selecionadas, ou a do cursor; dá a volta)';

  @override
  String get textViewPutCursorOnNote =>
      'Coloque o cursor numa nota de uma corda';

  @override
  String get textViewNoStringFree =>
      'Nenhuma outra corda tem espaço para esta nota ali';

  @override
  String get textViewBar =>
      'Barra de compasso: uma | em todas as cordas no cursor, ou nas linhas selecionadas';

  @override
  String get textViewSpacer =>
      'Espaçador: um - em cada linha da frase no cursor, ou nas linhas selecionadas';

  @override
  String get textViewEndsLast =>
      'Terminar juntas no último final: as linhas de cada frase (ou as selecionadas) vão até a mais longa';

  @override
  String get textViewEndsFirst =>
      'Terminar juntas no primeiro final: as linhas de cada frase (ou as selecionadas) são cortadas na mais curta, sem cortar notas';

  @override
  String get textViewPutCursorOnString =>
      'Coloque o cursor numa linha de corda';

  @override
  String get textViewNoStaff => 'Não há cordas para alinhar';

  @override
  String get textViewEndsAligned => 'Todas as cordas já terminam juntas';

  @override
  String get textViewNewStaff =>
      'Frase nova: seis linhas vazias, e B G D A E, com 80 caracteres de largura';

  @override
  String get textViewOvertypeOn =>
      'Sobrescrever: digitar substitui caracteres, as colunas não se movem';

  @override
  String get textViewOvertypeOff =>
      'Inserir: digitar empurra a linha para a direita';

  @override
  String get textViewVerticalOn =>
      'Seleção vertical: arrastar seleciona as mesmas colunas em cada linha';

  @override
  String get textViewVerticalOff =>
      'Seleção por linhas: arrastar seleciona o texto linha a linha';

  @override
  String textViewSelectAll(String shortcut) {
    return 'Selecionar tudo ($shortcut)';
  }

  @override
  String textViewSelectPhrase(String shortcut) {
    return 'Selecionar a frase; de novo, também a seguinte ($shortcut)';
  }

  @override
  String get textViewSelectionCopied => 'Seleção copiada';

  @override
  String get textViewNoNotesSelected => 'Não há notas na seleção';

  @override
  String get textViewFretLimit =>
      'Uma nota selecionada não pode ir além: os trastes vão de 0 a 99';

  @override
  String get textViewNoRoomSelected =>
      'Nenhuma corda tem espaço ali para todas as notas selecionadas';

  @override
  String get textViewSelectStrings => 'A seleção não tem linhas de corda';

  @override
  String get textViewNoPhrase => 'Não há nenhuma frase para selecionar';

  @override
  String get textViewNoMorePhrases => 'Não há mais frases abaixo';

  @override
  String get textViewNotation => 'Notação de tablatura';

  @override
  String get textViewNotationShow => 'Mostrar a notação de tablatura';

  @override
  String get textViewNotationHide => 'Ocultar a notação de tablatura';

  @override
  String get textViewNotationHammerOn => 'hammer-on';

  @override
  String get textViewNotationPullOff => 'pull-off';

  @override
  String get textViewNotationSlide => 'slide';

  @override
  String get textViewNotationBend => 'bend, release';

  @override
  String get textViewNotationVibrato => 'vibrato';

  @override
  String get textViewNotationMuted => 'nota fantasma / palm mute';

  @override
  String get textViewNotationSlur => 'ligado';

  @override
  String get textViewNotationBendParens => 'bend';

  @override
  String get textViewNotationTip => 'Dica';

  @override
  String get textViewNotationHeading1 => 'título, cabeçalho 1';

  @override
  String get textViewNotationHeading2 => 'cabeçalho 2';

  @override
  String get textViewSongDialogTitle => 'Corrigir pela tablatura da música';

  @override
  String get textViewSongLabel => 'Música e artista';

  @override
  String get textViewSongHelper =>
      'Buscado em sites de tablatura para corrigir a leitura';

  @override
  String get textViewCancel => 'Cancelar';

  @override
  String get textViewCheck => 'Verificar';

  @override
  String get textViewRemoved => 'removido';

  @override
  String get textViewPrevious => 'Anterior';

  @override
  String get textViewNext => 'Próxima';

  @override
  String textViewPosition(int index, int total) {
    return '$index de $total';
  }

  @override
  String textViewLineColumn(int line, int column) {
    return 'Linha $line, coluna $column';
  }

  @override
  String textViewLineStringColumn(int line, String string, int column) {
    return 'Linha $line ($string), coluna $column';
  }

  @override
  String get textViewReject => 'Rejeitar';

  @override
  String get textViewRejected => 'Rejeitada';

  @override
  String get textViewAccept => 'Aceitar';

  @override
  String get textViewAccepted => 'Aceita';

  @override
  String get textViewAll => 'Todas';

  @override
  String get textViewAcceptAll => 'Aceitar todas';

  @override
  String get textViewRejectAll => 'Rejeitar todas';

  @override
  String get textViewAllMenu => 'Todas…';

  @override
  String textViewDoneCount(int decided, int total) {
    return 'Concluir ($decided/$total)';
  }

  @override
  String get textViewDone => 'Concluir';

  @override
  String get textViewNoTextTab => 'Ainda não há tablatura em texto';

  @override
  String get textViewHiddenNotRead =>
      'As imagens estão ocultas e a tablatura não foi lida.';

  @override
  String get textViewHiddenStillRead =>
      'As imagens estão ocultas. Elas ainda são lidas: o texto aparece aqui.';

  @override
  String get textViewTextTab => 'Tablatura em texto';

  @override
  String get textViewOpen => 'Abrir';

  @override
  String textViewCouldNotOpen(String url) {
    return 'Não foi possível abrir $url';
  }

  @override
  String get textViewLinkCopied => 'Link copiado';

  @override
  String get textViewAddLink => 'Adicionar um link';

  @override
  String get textViewLink => 'Link';

  @override
  String get textViewEnterAddress => 'Digite um endereço web (https://…)';

  @override
  String get textViewTitleOptional => 'Título (opcional)';

  @override
  String get textViewTitleHint => 'Aula, gravação…';

  @override
  String get textViewAdd => 'Adicionar';

  @override
  String get textViewCantPlay => 'Este vídeo não pode ser reproduzido aqui';

  @override
  String get textViewVideo => 'Vídeo';

  @override
  String get textViewAudio => 'Gravação';

  @override
  String get fileAudioInSidebar =>
      'Toca na barra lateral. Escolha lá uma página ou um PDF para acompanhar.';

  @override
  String get textViewCantPlayAudio =>
      'Esta gravação não pode ser reproduzida aqui';

  @override
  String get textViewPlay => 'Reproduzir';

  @override
  String get textViewPause => 'Pausar';

  @override
  String get textViewCantShowPdf => 'Este PDF não pode ser exibido aqui';

  @override
  String get pdfZoomIn => 'Aumentar zoom';

  @override
  String get pdfZoomOut => 'Diminuir zoom';

  @override
  String get pdfTwoPagesTip => 'Duas páginas: mostrar este PDF de novo ao lado';

  @override
  String get pdfTwoPagesOn => 'Duas páginas: voltar a uma';

  @override
  String get homePrivacyPolicy => 'Política de privacidade';

  @override
  String get deleteAccountDone => 'Sua conta do tabs.cam foi excluída.';

  @override
  String get deleteAccountTitle => 'Excluir sua conta?';

  @override
  String get deleteAccountThisDeletes => 'Isto exclui:';

  @override
  String get deleteAccountEvents =>
      'Todos os seus eventos, na nuvem e neste dispositivo.';

  @override
  String get deleteAccountShares =>
      'Seus compartilhamentos: as pessoas com quem você compartilhou capturas deixam de tê-las.';

  @override
  String get deleteAccountSharedWithYou =>
      'As capturas compartilhadas com você: deixam de aparecer aqui.';

  @override
  String get deleteAccountCantUndo => 'Não é possível desfazer.';

  @override
  String get deleteAccountGoogleKept => 'Sua conta do Google não é excluída.';

  @override
  String get deleteAccountPremiumWeb =>
      'Uma assinatura do tabs.cam Premium não é cancelada: cancele-a no Substack, onde você assinou.';

  @override
  String get deleteAccountOtherDevices =>
      'Se o tabs.cam estiver conectado nos seus outros dispositivos, saia neles primeiro para que não enviem os eventos de novo.';

  @override
  String get deleteAccountCancel => 'Cancelar';

  @override
  String get deleteAccountButton => 'Excluir conta';

  @override
  String deleteAccountCouldnt(String error) {
    return 'Não foi possível excluir sua conta: $error';
  }

  @override
  String get deleteAccountDeleting => 'Excluindo sua conta';

  @override
  String get deleteAccountDeleted => 'Conta excluída';

  @override
  String get deleteAccountNotDeleted => 'Conta não excluída';

  @override
  String get deleteAccountClose => 'Fechar';

  @override
  String get deleteAccountTryAgain => 'Tentar de novo';

  @override
  String get deleteAccountStepCloud => 'Excluindo seus arquivos na nuvem…';

  @override
  String deleteAccountStepCloudCount(int done, int total) {
    return 'Excluindo seus arquivos na nuvem ($done de $total)…';
  }

  @override
  String get deleteAccountStepShares => 'Excluindo seus compartilhamentos…';

  @override
  String get deleteAccountStepDevice =>
      'Excluindo seus eventos neste dispositivo…';

  @override
  String deleteAccountStepDeviceCount(int done, int total) {
    return 'Excluindo seus eventos neste dispositivo ($done de $total)…';
  }

  @override
  String get deleteAccountStepSignOut => 'Saindo…';

  @override
  String get deleteAccountSignInAgain =>
      'Entre novamente para excluir sua conta.';

  @override
  String get deleteAccountSignedOutMeanwhile =>
      'Você saiu antes de a conta ser excluída. Seus arquivos na nuvem foram excluídos; entre e exclua a conta de novo para terminar.';

  @override
  String deleteAccountSharesFailed(String reason) {
    return 'Seus arquivos na nuvem foram excluídos, mas não seus compartilhamentos: $reason. Exclua a conta de novo para terminar.';
  }

  @override
  String get deleteAccountSignInAgainShort => 'entre novamente';

  @override
  String deleteAccountSharesFailedBecause(String error) {
    return 'Seus arquivos na nuvem foram excluídos, mas não seus compartilhamentos ($error). Exclua a conta de novo para terminar.';
  }

  @override
  String deleteAccountLeftHere(String error) {
    return 'Sua conta foi excluída e você saiu, mas alguns eventos deste dispositivo não puderam ser excluídos ($error): exclua-os pelo Início.';
  }

  @override
  String deleteAccountSomeFiles(int failed, int total) {
    return '$failed de $total arquivos na nuvem não puderam ser excluídos. Nada mais foi excluído e você continua conectado: tente de novo.';
  }

  @override
  String get deleteAccountKeptAppearing =>
      'Continuaram aparecendo arquivos na sua pasta na nuvem enquanto ela era esvaziada. Nada mais foi excluído: tente de novo.';

  @override
  String deleteAccountFilesHttp(int status) {
    return 'Não foi possível excluir seus arquivos na nuvem (HTTP $status). Nada mais foi excluído: tente de novo.';
  }

  @override
  String deleteAccountFilesCognito(String type) {
    return 'Não foi possível excluir seus arquivos na nuvem ($type). Nada foi excluído: tente de novo.';
  }

  @override
  String deleteAccountFilesError(String error) {
    return 'Não foi possível excluir seus arquivos na nuvem ($error). Nada mais foi excluído: tente de novo.';
  }

  @override
  String get accountPremiumNeedsGoogle => 'O Premium exige entrar com o Google';

  @override
  String get accountSignInWithApple => 'Iniciar sessão com a Apple';

  @override
  String get accountAppleSignInFailed =>
      'Não foi possível iniciar sessão com a Apple';

  @override
  String get accountAppleSignInExpired =>
      'Sua sessão da Apple expirou: entre novamente.';

  @override
  String get accountSessionEnded =>
      'Sua sessão foi encerrada (uma semana sem usar o tabs.cam, ou ela terminou em outro lugar): entre de novo.';

  @override
  String get accountAppleUnavailable =>
      'Iniciar sessão com a Apple não está disponível neste dispositivo.';

  @override
  String accountPrivateEmail(String provider) {
    return 'ID $provider (e-mail privado)';
  }

  @override
  String get profileLinkedAccounts => 'Contas vinculadas';

  @override
  String get profileLinkedIntro =>
      'Qualquer uma destas contas acessa as mesmas capturas, e o perfil tem as funções de todas.';

  @override
  String get profileOwner => 'Principal';

  @override
  String get profileThisAccount => 'Esta conta';

  @override
  String get profileUnlink => 'Desvincular';

  @override
  String get profileLinkAnother => 'Vincular outra conta';

  @override
  String get profileGetCode => 'Gerar um código';

  @override
  String get profileCodeHow =>
      'Em até 10 minutos, entre com a outra conta e digite este código em Contas vinculadas.';

  @override
  String get profileCopyCode => 'Copiar o código';

  @override
  String get profileHaveCode =>
      'Tem um código da sua outra conta? Digite-o para vincular esta conta a ela.';

  @override
  String get profileCodeLabel => 'Código de vinculação';

  @override
  String get profileLinkThis => 'Vincular esta conta';

  @override
  String get profileLinkThisNote =>
      'Esta conta passa a usar o perfil e as capturas da outra conta.';

  @override
  String get profileCodeWrong =>
      'Esse código está errado, já foi usado ou expirou.';

  @override
  String get profileCantLink =>
      'Esta conta não pode ser vinculada: tem capturas próprias na nuvem ou outras contas vinculadas a ela.';

  @override
  String get profileTooManyTries =>
      'Tentativas demais: espere um minuto e tente de novo.';

  @override
  String profileLinkFailed(String error) {
    return 'Não foi possível vincular: $error';
  }

  @override
  String profileLinked(String profileId) {
    return 'Vinculada: esta conta agora usa o perfil $profileId';
  }

  @override
  String profileId(String profileId) {
    return 'Perfil: $profileId';
  }

  @override
  String profileRoles(String roles) {
    return 'Funções: $roles';
  }

  @override
  String get profileNotOwner =>
      'Só a conta principal do perfil pode excluí-lo. Para sair, desvincule esta conta em Contas vinculadas.';

  @override
  String accountSignedInWith(String provider) {
    return 'Conectado com $provider';
  }

  @override
  String get accountDeleteNote =>
      'Exclui seus eventos na nuvem e neste dispositivo, e seus compartilhamentos.';

  @override
  String get homeAddDocument => 'Documento';

  @override
  String get homeAddDocumentDetail => 'Arquivos PDF';

  @override
  String get eventAddDocument => 'Documento';

  @override
  String get eventAddDocumentDetail => 'Arquivos PDF';

  @override
  String get eventRenameFile => 'Renomear arquivo';

  @override
  String get eventFileDetails => 'Detalhes';

  @override
  String get eventLinkCopied => 'Link copiado';

  @override
  String get textViewFixLinedUp =>
      'Tablatura alinhada: as barras e o fim de cada corda coincidem';

  @override
  String get textViewFixAlreadyLinedUp =>
      'As cordas da tablatura já estão alinhadas';

  @override
  String get textViewFixLinedUpPremium =>
      'Tablatura alinhada. Conferir com a música online faz parte do tabs.cam Premium.';

  @override
  String get welcomeBody =>
      'Digitalize tablaturas de violão, leia-as como texto e compartilhe-as. Entre para começar: suas capturas ficam em todos os dispositivos em que você entrar.';

  @override
  String get dropFilesToAdd => 'Solte os arquivos para adicioná-los';

  @override
  String get deleteAccountAppleCanceled =>
      'Seus arquivos na nuvem foram apagados, mas não sua conta: a confirmação da Apple foi cancelada. Apague sua conta de novo para terminar.';

  @override
  String get deleteAccountAppleOtherId =>
      'Esse é outro Apple ID: confirme com o Apple ID com que você entrou.';

  @override
  String get eventYourFiles => 'Seus arquivos';

  @override
  String eventYourFilesDetail(String owner) {
    return 'Só você e $owner os veem';
  }

  @override
  String eventFilesFrom(String person) {
    return 'De $person';
  }

  @override
  String get eventSomeone => 'alguém';

  @override
  String get eventPublishHint => 'Só você os vê até publicá-los';

  @override
  String get eventPublish => 'Publicar: todos veem';

  @override
  String get eventUnpublish => 'Publicado: toque para retirar';

  @override
  String get eventPublished => 'Publicado';

  @override
  String eventPublishedSnack(String name) {
    return '$name publicado: agora todos veem';
  }

  @override
  String get eventCouldntPublish => 'Não foi possível publicar';

  @override
  String get emailSignInButton => 'Entrar com e-mail';

  @override
  String get emailSignInTitle => 'Entrar com e-mail';

  @override
  String get emailSignInIntro =>
      'Digite seu endereço de e-mail: enviaremos um código para entrar. Sem senha.';

  @override
  String get emailSignInAddress => 'Endereço de e-mail';

  @override
  String get emailSignInSend => 'Enviar código';

  @override
  String emailSignInSent(String email) {
    return 'Enviamos um código para $email. Digite-o aqui, ou toque no link do e-mail.';
  }

  @override
  String get emailSignInCode => 'Código';

  @override
  String get emailSignInVerify => 'Entrar';

  @override
  String get emailSignInResend => 'Enviar um novo código';

  @override
  String get emailSignInOther => 'Usar outro endereço';

  @override
  String get emailSignInBadAddress => 'Isso não é um endereço de e-mail.';

  @override
  String get emailSignInBadCode =>
      'Esse código não está certo ou expirou: confira, ou envie um novo.';

  @override
  String get emailSignInTooMany =>
      'Tentativas demais: espere alguns minutos e tente de novo.';

  @override
  String emailSignInFailed(String error) {
    return 'Não foi possível entrar: $error';
  }

  @override
  String get emailSignInExpired =>
      'Sua sessão com e-mail expirou: entre de novo.';

  @override
  String get emailSignInUnavailable =>
      'Entrar com e-mail não está configurado nesta versão.';

  @override
  String get ownTabsNote =>
      'O tabs.cam é para músicos praticando com suas próprias tablaturas. Adicione só o que você tem direito de usar: tablaturas que você escreveu, as do seu professor, as que comprou ou as de uso livre.';

  @override
  String get installTitle => 'Instale o app no celular';

  @override
  String get installIntro =>
      'O tabs.cam ainda não está nas lojas de apps. Instale-o no celular pelo GitHub:';

  @override
  String get installIphone => 'iPhone';

  @override
  String get installAndroid => 'Android';

  @override
  String get installIphoneTitle => 'Instalar no iPhone';

  @override
  String get installIphoneSteps =>
      'O iPhone só instala apps da App Store ou assinados por um desenvolvedor da Apple, e a versão do GitHub não é assinada. Compile-a num Mac com Xcode e Flutter, assinada com a sua própria conta Apple (uma gratuita serve):\n\n1. Baixe o código do tabs.cam do GitHub e configure o seu time da Apple, como diz o guia.\n2. Conecte o iPhone ao Mac por USB e ative o Modo de Desenvolvedor (Ajustes → Privacidade e Segurança → Modo de Desenvolvedor).\n3. Compile e instale a versão com o comando do guia. Ela é instalada sobre o tabs.cam e mantém os seus eventos.\n4. Na primeira vez, confie no desenvolvedor no iPhone: Ajustes → Geral → VPN e Gerenciamento de Dispositivos.\n\nCom uma conta Apple gratuita, o app para de abrir depois de 7 dias: instale-o de novo.';

  @override
  String get installAndroidTitle => 'Instalar no Android';

  @override
  String get installAndroidSteps =>
      '1. No celular, abra a versão mais recente do tabs.cam no GitHub (o botão abaixo).\n2. Em Assets, toque no arquivo que termina em -android.apk para baixá-lo.\n3. Abra o arquivo baixado. Na primeira vez, o Android pede para permitir que o navegador instale apps: permita (Configurações → Apps → Acesso especial a apps → Instalar apps desconhecidos).\n4. Toque em Instalar, ou Atualizar se o tabs.cam já estiver instalado. Atualizar mantém os seus eventos.\n\nEntrar com o Google ainda não funciona nessas versões.';

  @override
  String get installOpenRelease => 'Abrir a versão no GitHub';

  @override
  String get installOpenGuide => 'Abrir o guia no GitHub';

  @override
  String get dictionary => 'Dicionário';

  @override
  String get dictionaryHint => 'Digite o que quiser';

  @override
  String get dictionaryChord => 'Acorde';

  @override
  String get dictionaryScale => 'Escala';

  @override
  String dictionaryWriteChord(String frets) {
    return 'Escrever $frets no texto';
  }

  @override
  String dictionaryWriteScale(String scale) {
    return 'Escrever $scale no texto';
  }

  @override
  String dictionaryPin(String name) {
    return 'Fixar $name nesta captura';
  }

  @override
  String dictionaryUnpin(String name) {
    return 'Desafixar $name';
  }

  @override
  String get dictionaryPinned => 'Fixados';

  @override
  String dictionaryLookUp(String name) {
    return 'Consultar $name';
  }

  @override
  String get dictionaryWriteBusy => 'O texto não pode ser alterado agora';

  @override
  String get dictionaryNoVoicings => 'Não há como tocá-lo em quatro casas.';

  @override
  String dictionaryAlsoWritten(String forms) {
    return 'Também se escreve $forms';
  }

  @override
  String get dictionaryHalfDiminished => 'meio-diminuto';

  @override
  String get dictionaryMajorSeventh => 'sétima maior';

  @override
  String get dictionaryMinorMajorSeventh => 'menor com sétima maior';

  @override
  String get dictionaryDiminished => 'diminuto';

  @override
  String get dictionaryDiminishedSeventh => 'sétima diminuta';

  @override
  String get dictionaryAugmented => 'aumentado';

  @override
  String get dictionarySymbols => 'Símbolos de acordes';

  @override
  String get dictionarySymbolsTyping =>
      'Para digitá-los: no celular, segure o o para ø e º; no Mac, ⌥O digita ø, ⌥J ∆ e ⌥0 º. Ou escreva as letras (m7b5, 7M ou ^7, dim ou o, aug) ou o nome (meio-diminuto).';

  @override
  String dictionaryYouTube(String query) {
    return 'Não é um acorde nem uma escala: “$query” no YouTube e no Cifra Club.';
  }

  @override
  String get dictionarySearchYouTube => 'Pesquisar no YouTube';

  @override
  String get dictionaryYouTubeSearching => 'Pesquisando no YouTube…';

  @override
  String get dictionaryYouTubeNone => 'O YouTube não encontrou vídeos.';

  @override
  String get dictionaryYouTubeFailed =>
      'Não foi possível carregar os resultados do YouTube.';

  @override
  String get dictionaryYouTubeOpen => 'Abrir no YouTube';

  @override
  String get dictionaryAddLink => 'Adicionar à captura';

  @override
  String get dictionaryNewCapture => 'Nova captura com isto';

  @override
  String get dictionaryLinkAdded => 'Link adicionado à captura';

  @override
  String get dictionaryLinkThere => 'Esse link já está na captura';

  @override
  String get dictionaryCifraClub => 'Tablaturas no Cifra Club';

  @override
  String get dictionaryCifraClubSearching => 'Pesquisando no Cifra Club…';

  @override
  String get dictionaryCifraClubNone =>
      'O Cifra Club não encontrou tablaturas.';

  @override
  String get dictionaryCifraClubFailed =>
      'Não foi possível carregar os resultados do Cifra Club.';

  @override
  String get dictionaryCifraClubOpen => 'Abrir no Cifra Club';

  @override
  String dictionaryFret(int fret) {
    return '$fretª';
  }

  @override
  String get dictionaryScaleMajor => 'maior';

  @override
  String get dictionaryScaleMinor => 'menor';

  @override
  String get dictionaryScaleHarmonicMinor => 'menor harmônica';

  @override
  String get dictionaryScaleMelodicMinor => 'menor melódica';

  @override
  String get dictionaryScaleMajorPentatonic => 'pentatônica maior';

  @override
  String get dictionaryScaleMinorPentatonic => 'pentatônica menor';

  @override
  String get dictionaryScaleBlues => 'blues';

  @override
  String get dictionaryScaleMajorBlues => 'blues maior';

  @override
  String get dictionaryScaleDorian => 'dórica';

  @override
  String get dictionaryScalePhrygian => 'frígia';

  @override
  String get dictionaryScaleLydian => 'lídia';

  @override
  String get dictionaryScaleMixolydian => 'mixolídia';

  @override
  String get dictionaryScaleLocrian => 'lócria';

  @override
  String get dictionaryScalePhrygianDominant => 'frígia dominante';

  @override
  String get dictionaryScaleLydianDominant => 'lídia dominante';

  @override
  String get dictionaryScaleHarmonicMajor => 'maior harmônica';

  @override
  String get dictionaryScaleDoubleHarmonic => 'dupla harmônica';

  @override
  String get dictionaryScaleWholeTone => 'de tons inteiros';

  @override
  String get dictionaryScaleDiminished => 'diminuta';

  @override
  String get dictionaryScaleDominantDiminished => 'diminuta dominante';

  @override
  String get dictionaryScaleChromatic => 'cromática';

  @override
  String get videoEditTool => 'Editar';

  @override
  String get videoEditNotHere => 'Aqui não dá para editar vídeos';

  @override
  String videoEditKeep(String start, String end) {
    return 'Manter $start–$end';
  }

  @override
  String get videoEditTrimStart => 'Começar aqui';

  @override
  String get videoEditTrimEnd => 'Terminar aqui';

  @override
  String get videoEditSpaceKey => 'espaço';

  @override
  String get videoEditToStart => 'Ao início (Home)';

  @override
  String get videoEditToEnd => 'Ao fim (End)';

  @override
  String get videoEditPickTrack => 'Escolher uma faixa';

  @override
  String get videoEditChangeTrack => 'Trocar';

  @override
  String get videoEditTrackFile => 'Um arquivo de som…';

  @override
  String get videoEditTrackWith => 'A faixa começa junto com o vídeo';

  @override
  String videoEditTrackAfter(String time) {
    return 'A faixa começa $time depois do vídeo';
  }

  @override
  String videoEditTrackBefore(String time) {
    return 'A faixa começa $time antes do vídeo';
  }

  @override
  String get dictionaryHide => 'Ocultar o dicionário';

  @override
  String get dictionaryToBottom => 'Mostrar o dicionário embaixo';

  @override
  String get dictionaryToSide => 'Mostrar o dicionário ao lado';

  @override
  String get videoEditTrackBar =>
      'Ao longo do vídeo: arraste para mover, as pontas para cortar';

  @override
  String videoEditCutStartAt(String time) {
    return 'Início $time';
  }

  @override
  String videoEditCutEndAt(String time) {
    return 'Fim $time';
  }

  @override
  String get videoEditStartEarlier => 'Começar 0,05 s antes';

  @override
  String get videoEditStartLater => 'Começar 0,05 s depois';

  @override
  String get videoEditEndEarlier => 'Terminar 0,05 s antes';

  @override
  String get videoEditEndLater => 'Terminar 0,05 s depois';

  @override
  String get videoEditTrackEarlier => '0,05 s antes';

  @override
  String get videoEditTrackLater => '0,05 s depois';

  @override
  String videoEditTrackVolumeLevel(int percent) {
    return '$percent%';
  }

  @override
  String videoEditTrackUsed(String start, String end) {
    return 'Usando $start–$end da faixa';
  }

  @override
  String get videoEditPickSong => 'Escolher uma música';

  @override
  String get videoEditSongWith => 'A música começa junto com o vídeo';

  @override
  String videoEditSongAfter(String time) {
    return 'A música começa $time depois do vídeo';
  }

  @override
  String videoEditSongBefore(String time) {
    return 'A música começa $time antes do vídeo';
  }

  @override
  String get videoEditSongLined => 'Alinhada como tocou enquanto você gravava';

  @override
  String get videoEditSongLinedSound => 'Alinhada pelo som dela no take';

  @override
  String get videoEditCutToSong => 'Cortar na música';

  @override
  String get videoEditCutToSongTip =>
      'Mantém o take de onde a música começa até onde ela para';

  @override
  String videoEditSongLinedLater(String time) {
    return 'Alinhada como foi gravada, movida $time depois';
  }

  @override
  String videoEditSongLinedEarlier(String time) {
    return 'Alinhada como foi gravada, movida $time antes';
  }

  @override
  String videoEditSongUsed(String start, String end) {
    return 'Usando $start–$end da música';
  }

  @override
  String get videoEditLaneTake => 'Take';

  @override
  String get videoEditLaneSong => 'Música';

  @override
  String get videoEditLaneVideo => 'Som do vídeo';

  @override
  String get videoEditLaneTrack => 'Faixa';

  @override
  String get videoEditAddSong => 'Adicionar uma música';

  @override
  String get videoEditAddTrack => 'Adicionar uma faixa';

  @override
  String get videoEditRemoveSong => 'Remover';

  @override
  String videoEditLaneVolume(String lane) {
    return 'Volume ($lane)';
  }

  @override
  String videoEditLaneMute(String lane) {
    return 'Silenciar ($lane)';
  }

  @override
  String videoEditLaneUnmute(String lane) {
    return 'Ativar o som ($lane)';
  }

  @override
  String get videoEditTakeBar =>
      'O vídeo inteiro, com a parte mantida em destaque: arraste as pontas para cortá-lo, e os dois sons junto';

  @override
  String get videoEditKeptStart => 'Início da parte mantida';

  @override
  String get videoEditKeptEnd => 'Fim da parte mantida';

  @override
  String get videoEditRuler =>
      'Onde a prévia está: toque ou arraste para ir a outro ponto';

  @override
  String get videoEditAbout => 'Sobre a edição';

  @override
  String get eventPlayLink => 'Reproduzir em uma nova aba';

  @override
  String get eventPlayFile => 'Abrir para tocar junto';

  @override
  String get videoEditKept =>
      'Sua edição fica guardada enquanto você a faz e toca com o vídeo; Baixar cria um arquivo dela.';

  @override
  String get videoEditReset => 'Restaurar';

  @override
  String get videoEditDownload => 'Baixar';

  @override
  String get videoEditDownloadMore => 'Mais downloads';

  @override
  String videoEditDownloadVideo(String format) {
    return 'O vídeo ($format)';
  }

  @override
  String videoEditDownloadSilent(String format) {
    return 'O vídeo sem som ($format)';
  }

  @override
  String videoEditDownloadSound(String format) {
    return 'Só o som ($format)';
  }

  @override
  String get videoEditDownloadParts => 'Os arquivos separados (ZIP)';

  @override
  String get videoEditDownloading => 'Criando o arquivo…';

  @override
  String get videoEditCouldntDownload => 'Não deu para criar o arquivo';

  @override
  String get videoEditOnTheVideo => 'No vídeo';

  @override
  String get videoEditLayerTab => 'Tablatura';

  @override
  String get videoEditLayerTabAbout =>
      'A tablatura embaixo, como aparecia ao gravar';

  @override
  String get videoEditTabInPicture => 'Este take tem a tablatura na imagem';

  @override
  String get videoEditTabNotKept =>
      'Este take é de uma versão anterior: a tablatura não pode ser desenhada sobre ele';

  @override
  String get videoEditLayerTitle => 'Título';

  @override
  String get videoEditTitleEdit => 'Editar o título';

  @override
  String get videoEditTitleAbout =>
      'No canto superior esquerdo · os primeiros e os últimos 15 s';

  @override
  String get videoEditTitleLine1 => 'Primeira linha';

  @override
  String get videoEditTitleLine2 => 'Segunda linha';

  @override
  String get videoEditTitleCapture => 'Usar o nome da captura';

  @override
  String get videoEditTitleOff => 'Sem título';

  @override
  String get videoEditLayerWatermark => 'Marca d\'água';

  @override
  String videoEditWatermarkAbout(String text) {
    return '“$text”, em letras pequenas, no canto inferior direito';
  }

  @override
  String get videoEditWatermarkLocked => 'O Premium remove a marca d\'água';

  @override
  String get videoEditFades => 'Fades';

  @override
  String get videoEditFadesAbout =>
      'O vídeo surge do preto e termina no preto, com os dois sons';

  @override
  String get videoEditMaster => 'Master';

  @override
  String get videoEditMasterAbout => 'Os dois sons juntos, até 200%';

  @override
  String get videoEditFadeIn => 'Fade de entrada';

  @override
  String get videoEditFadeOut => 'Fade de saída';

  @override
  String videoEditFadeSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get videoEditFadesOff => 'Sem fades';

  @override
  String get videoEditTabStyle => 'Estilo da tablatura';

  @override
  String get videoEditTabStyleAbout => 'Como a tablatura aparece sobre o vídeo';

  @override
  String get videoEditTabStyleEdit => 'Mudar como a tablatura aparece';

  @override
  String get videoEditTabSize => 'Tamanho';

  @override
  String get videoEditTabBackground => 'Fundo';

  @override
  String get videoEditTabColors => 'Cores';

  @override
  String videoEditTabPercent(int percent) {
    return '$percent%';
  }

  @override
  String get videoEditTabColorsDark => 'Branco sobre preto';

  @override
  String get videoEditTabColorsGold => 'Dourado sobre preto';

  @override
  String get videoEditTabColorsPrimary => 'Âmbar sobre preto';

  @override
  String get videoEditTabColorsSecondary => 'Areia sobre preto';

  @override
  String get videoEditTabAlign => 'Alinhamento';

  @override
  String get videoEditTabAlignLeft => 'Esquerda';

  @override
  String get videoEditTabAlignCenter => 'Centro';

  @override
  String get videoEditTabAlignRight => 'Direita';

  @override
  String get videoEditTabStyleReset => 'Estilo padrão';

  @override
  String get videoEditPictureSmaller => 'Tablatura menor';

  @override
  String get videoEditPictureLarger => 'Tablatura maior';

  @override
  String get videoEditPictureResize =>
      'Arraste para cima ou para baixo para mudar o tamanho da tablatura';

  @override
  String get videoEditPictureHideTab => 'Ocultar a tablatura';

  @override
  String get videoEditPictureHideTitle => 'Ocultar o título';

  @override
  String get videoEditPictureHideWatermark => 'Ocultar a marca d\'água';

  @override
  String get metronome => 'Metrônomo';

  @override
  String get metronomeHide => 'Ocultar o metrônomo';

  @override
  String get metronomeSlower => 'Mais lento';

  @override
  String get metronomeFaster => 'Mais rápido';

  @override
  String get metronomeTimeSignature => 'Compasso';

  @override
  String get metronomeEighths =>
      'Cada clique é uma colcheia; o primeiro de cada grupo é acentuado.';

  @override
  String get metronomeStart => 'Iniciar';

  @override
  String get metronomeStop => 'Parar';

  @override
  String metronomeFailed(String error) {
    return 'O metrônomo não pode tocar aqui: $error';
  }

  @override
  String get deleteDontAskAgain => 'Não perguntar de novo';

  @override
  String get deleteAskTitle => 'Perguntar antes de excluir';

  @override
  String get deleteAskOn =>
      'Excluir uma captura ou um arquivo pergunta antes, neste dispositivo.';

  @override
  String get deleteAskOff =>
      'Algumas exclusões acontecem na hora, sem perguntar. Ative para voltar a perguntar.';

  @override
  String get trashTitle => 'Excluídos';

  @override
  String get trashEmpty =>
      'Nada excluído. O que você excluir fica aqui até você apagar de vez.';

  @override
  String trashSummary(String items) {
    return '$items, guardados até você apagar de vez.';
  }

  @override
  String trashCaptures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count capturas',
      one: '1 captura',
    );
    return '$_temp0';
  }

  @override
  String trashFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos',
      one: '1 arquivo',
    );
    return '$_temp0';
  }

  @override
  String get trashShow => 'Mostrar';

  @override
  String get trashPurge => 'Apagar de vez';

  @override
  String get trashPurgeTitle => 'Apagar de vez tudo o que foi excluído?';

  @override
  String get trashPurgeBody =>
      'As capturas e os arquivos excluídos são apagados de vez, em todos os dispositivos e na nuvem. Não dá para desfazer.';

  @override
  String get trashPurged => 'Apagado de vez';

  @override
  String trashCouldntPurge(String error) {
    return 'Não foi possível apagar de vez: $error';
  }

  @override
  String get trashRestore => 'Restaurar';

  @override
  String trashRestored(String name) {
    return '\"$name\" restaurado';
  }

  @override
  String get trashCapturesHeading => 'Capturas';

  @override
  String trashFilesOf(String title) {
    return 'Arquivos excluídos de \"$title\"';
  }

  @override
  String trashDeletedOn(String date) {
    return 'Excluída em $date';
  }

  @override
  String deletedItem(String name) {
    return '\"$name\" excluído: restaure pelo Perfil até apagar de vez';
  }

  @override
  String get deleteUndo => 'Desfazer';

  @override
  String get camNotReadable =>
      'A câmera não liga: outro app pode estar usando (Teams, Zoom, o app Câmera). Feche-o e tente de novo, ou troque de câmera.';

  @override
  String get camTryAgain => 'Tentar de novo';

  @override
  String get videoEditLaneChannels => 'Canais';

  @override
  String get videoEditChannelsStereo => 'Estéreo';

  @override
  String get videoEditChannelsStereoTip => 'Como foi gravado';

  @override
  String get videoEditChannelsLeft => 'Esquerdo';

  @override
  String get videoEditChannelsLeftTip => 'O canal esquerdo nos dois lados';

  @override
  String get videoEditChannelsRight => 'Direito';

  @override
  String get videoEditChannelsRightTip => 'O canal direito nos dois lados';

  @override
  String get videoEditChannelsMono => 'Mono';

  @override
  String get videoEditChannelsMonoTip =>
      'Os dois canais misturados, nos dois lados';

  @override
  String get videoEditLaneBalance => 'Balanço';

  @override
  String get videoEditBalanceCentre => 'Centro';

  @override
  String get videoEditStereoPreviewNote =>
      'O download tem os canais e o balanço; a pré-visualização toca o som como foi gravado.';

  @override
  String get videoEditStemsSplit => 'Separar em instrumentos';

  @override
  String get videoEditStemsTip =>
      'Uma separação aproximada por enquanto: o baixo abaixo de 200 Hz, a bateria acima de 4 kHz, a voz no centro da mixagem e o resto nas laterais.';

  @override
  String get videoEditStemVocals => 'Voz';

  @override
  String get videoEditStemDrums => 'Bateria';

  @override
  String get videoEditStemBass => 'Baixo';

  @override
  String get videoEditStemOther => 'Outros';

  @override
  String get videoEditStemsPreviewNote =>
      'O download tem os níveis dos instrumentos; a pré-visualização toca o som como foi gravado.';

  @override
  String videoEditBalanceLeft(int percent) {
    return 'E $percent';
  }

  @override
  String videoEditBalanceRight(int percent) {
    return 'D $percent';
  }

  @override
  String get keysHelp => 'Atalhos de teclado';

  @override
  String get keysHelpTooltip => 'Atalhos de teclado (H)';

  @override
  String get keysTab => 'Passar a tablatura';

  @override
  String get keysNextPhrase =>
      'Próxima frase (também com um pedal de virar página)';

  @override
  String get keysPreviousPhrase =>
      'Frase anterior (também ←, se nada estiver tocando)';

  @override
  String get keysTakes => 'Takes';

  @override
  String get keysRetake =>
      'Começar um take com a música do início; gravando, descartar o take e gravá-lo de novo';

  @override
  String get keysCut =>
      'Começar um take com a música do início; gravando, salvar o take e começar o próximo, a música de novo do início';

  @override
  String get keysPlayAlongCam =>
      'Tocar junto (com a barra lateral aberta; ↑ e ↓ passam a tablatura)';

  @override
  String get keysPlayAlongPlayer => 'Tocar junto (com a barra lateral aberta)';

  @override
  String get keysPlayPause => 'Tocar ou pausar a música';

  @override
  String get keysRestart => 'Voltar ao início, com a contagem';

  @override
  String get keysSkip => '10 segundos para trás ou para a frente';

  @override
  String get keysPreview => 'Prévia';

  @override
  String get keysPlayPausePreview => 'Tocar ou pausar a prévia';

  @override
  String get keysToStart => 'Ao início da parte mantida (de novo: do vídeo)';

  @override
  String get keysToEnd => 'Ao fim da parte mantida (de novo: do vídeo)';

  @override
  String get keysStepTenth => 'Um décimo de segundo para trás ou para a frente';

  @override
  String get keysStepSecond => 'Um segundo para trás ou para a frente';

  @override
  String get keysGeneral => 'Em todo lugar';

  @override
  String get keysShowHelp => 'Mostrar ou ocultar estes atalhos';

  @override
  String get keysInFields =>
      'Digitando em um campo, as teclas digitam normalmente.';

  @override
  String get keySpace => 'Espaço';

  @override
  String get keyAnyKey => 'Qualquer tecla';

  @override
  String get keyBackspace => 'Backspace';

  @override
  String get keyPageUp => 'Page Up';

  @override
  String get keyHome => 'Home';

  @override
  String get keyEnd => 'End';

  @override
  String get keyShift => 'Shift';

  @override
  String get keysTextView => 'Na visualização de texto';

  @override
  String get keysSelectAll => 'Selecionar todo o texto';

  @override
  String get keysSelectPhrase =>
      'Selecionar a frase do cursor; de novo, também a seguinte';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keysController => 'Controle de videogame';

  @override
  String get buttonCross => 'Xis';

  @override
  String get buttonCircle => 'Círculo';

  @override
  String get buttonSquare => 'Quadrado';

  @override
  String get buttonTriangle => 'Triângulo';

  @override
  String get buttonDpad => 'Direcional';

  @override
  String get videoEditDelay => 'Atraso';

  @override
  String get videoEditDelayHint =>
      'Para corrigir o atraso de uma caixa de som ou fones Bluetooth, um milissegundo de cada vez.';

  @override
  String videoEditDelayEarlier(int ms) {
    return '$ms ms antes';
  }

  @override
  String videoEditDelayLater(int ms) {
    return '$ms ms depois';
  }

  @override
  String get videoEditDelayType => 'Digite o atraso';

  @override
  String get videoEditDelayTitle => 'Atraso da música';

  @override
  String get videoEditDelayHelp => 'Milissegundos: + depois, − antes';

  @override
  String get videoEditDelaySet => 'Aplicar';

  @override
  String get videoEditAutoAlign => 'Auto-alinhar';

  @override
  String get videoEditAutoAlignTip =>
      'Procura onde a música se alinha com o take: pelos sons, ou com fones por uma gravação da parte que você toca, ou pelo ritmo';

  @override
  String get videoEditAutoAlignTrackTip =>
      'Procura onde a faixa se alinha com o vídeo, pelos sons, ou pelo ritmo';

  @override
  String videoEditAlignListening(int done, int total) {
    return 'Ouvindo… $done de $total';
  }

  @override
  String get videoEditAlignedSync =>
      'Encontrada pelo som dela no take, e alinhada ali';

  @override
  String videoEditAlignedLater(int ms) {
    return 'Alinhada pelo som: movida $ms ms depois';
  }

  @override
  String videoEditAlignedEarlier(int ms) {
    return 'Alinhada pelo som: movida $ms ms antes';
  }

  @override
  String get videoEditAlignedSame => 'Alinhada pelo som: já estava ali';

  @override
  String videoEditAlignedRoughLater(int ms, int spread) {
    return 'Alinhada pelo som, mais ou menos: movida $ms ms depois; as partes dela diferem $spread ms';
  }

  @override
  String videoEditAlignedRoughEarlier(int ms, int spread) {
    return 'Alinhada pelo som, mais ou menos: movida $ms ms antes; as partes dela diferem $spread ms';
  }

  @override
  String videoEditAlignedRhythmLater(int ms) {
    return 'Alinhada pelo ritmo: movida $ms ms depois (pode estar um tempo fora)';
  }

  @override
  String videoEditAlignedRhythmEarlier(int ms) {
    return 'Alinhada pelo ritmo: movida $ms ms antes (pode estar um tempo fora)';
  }

  @override
  String get videoEditAlignedRhythmSame =>
      'Alinhada pelo ritmo: já estava ali (pode estar um tempo fora)';

  @override
  String videoEditAlignedGuideLater(String guide, int ms) {
    return 'Alinhada pelo que você toca, com “$guide”: movida $ms ms depois';
  }

  @override
  String videoEditAlignedGuideEarlier(String guide, int ms) {
    return 'Alinhada pelo que você toca, com “$guide”: movida $ms ms antes';
  }

  @override
  String videoEditAlignedGuideSame(String guide) {
    return 'Alinhada pelo que você toca, com “$guide”: já estava ali';
  }

  @override
  String get videoEditAlignNotFound =>
      'A música não foi encontrada no som do take, nem pelo ritmo: aproxime o zoom e arraste-a sob o take, ou ajuste-a de ouvido';

  @override
  String get videoEditAlignNotFoundTrack =>
      'A faixa não foi encontrada no som do vídeo, nem pelo ritmo: aproxime o zoom e arraste-a, ou ajuste-a de ouvido';

  @override
  String get videoEditAlignUnread => 'Os sons não puderam ser lidos aqui';

  @override
  String videoEditSongOut(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'speaker': 'o alto-falante',
      'wired': 'fones com fio',
      'bluetooth': 'Bluetooth',
      'usb': 'um dispositivo USB',
      'airplay': 'AirPlay',
      'other': 'outra saída',
    });
    return 'Tocou por $_temp0';
  }

  @override
  String videoEditSongOutLatency(int ms) {
    return '; o dispositivo informou $ms ms';
  }

  @override
  String get videoEditSongOutChanged => '; a saída mudou durante o take';

  @override
  String videoEditOutName(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'wired': 'estes fones',
      'bluetooth': 'este dispositivo Bluetooth',
      'usb': 'este dispositivo USB',
      'other': 'esta saída',
    });
    return '$_temp0';
  }

  @override
  String videoEditSongDelayRemember(String delay, String output) {
    return 'Lembrar $delay para $output';
  }

  @override
  String videoEditSongDelayForget(String output) {
    return 'Esquecer o atraso de $output';
  }

  @override
  String videoEditSongDelayKept(String output) {
    return 'Guardado para $output: os takes por ele abrem com este atraso';
  }

  @override
  String get downloadSettings => 'Configurações do download';

  @override
  String get downloadSettingsHide => 'Ocultar as configurações do download';

  @override
  String get sidebarPlayAlong => 'Tocar junto';

  @override
  String get sidebarDownload => 'Download';

  @override
  String get sidebarHide => 'Ocultar a barra lateral';

  @override
  String get downloadTabCam =>
      'O download de um take é ajustado enquanto ele é editado: o que vai sobre o vídeo, como soa e a música.';

  @override
  String get videoEditMore => 'Mais';

  @override
  String get videoEditMainAdd => 'Tocar junto com uma música…';

  @override
  String get videoEditMainPlay => 'Tocar a música';

  @override
  String get videoEditMainPause => 'Pausar a música';

  @override
  String get videoEditMainBar =>
      'A música com que você toca: toque ou arraste para ir até lá';

  @override
  String get videoEditRecBar =>
      'O take que está sendo gravado: onde a música toca nele';

  @override
  String get videoEditRecTake => 'O take: onde ele acompanhou a música';

  @override
  String get videoEditRecUnplaced => 'O take: não foi com esta música';

  @override
  String get videoEditRecPlay => 'Tocar o take';

  @override
  String get videoEditRecStop => 'Parar o take';

  @override
  String get videoEditRecEdit => 'Editar o take';

  @override
  String get videoEditRecOver => 'Gravar sobre este';

  @override
  String get shareWhoCanOpen => 'Quem pode abrir';

  @override
  String get sharePublic => 'Pública';

  @override
  String get sharePublicDetail =>
      'Qualquer pessoa pode encontrá-la, no dicionário do tabs.cam e nos buscadores, e abri-la. Torne pública só o que você tem o direito de compartilhar.';

  @override
  String get shareUnlisted => 'Não listada';

  @override
  String get shareUnlistedDetail => 'Qualquer pessoa com o link pode abri-la.';

  @override
  String get sharePrivate => 'Privada';

  @override
  String get sharePrivateDetail => 'Só você pode abri-la, mesmo com o link.';

  @override
  String get shareDone => 'Pronto';

  @override
  String get linkPrivate => 'Esta captura é privada: só o dono pode abri-la.';

  @override
  String get dictionaryPublic => 'Públicas no tabs.cam';

  @override
  String get dictionaryPublicOpen => 'Abrir no tabs.cam';

  @override
  String get dictionaryMine => 'Minhas capturas';

  @override
  String get dictionaryMineOpen => 'Abrir a captura';
}
