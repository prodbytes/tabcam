// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystem => 'Idioma del dispositivo';

  @override
  String get accountSignIn => 'Iniciar sesión';

  @override
  String get accountSignInIntro =>
      'Inicia sesión para leer tablaturas, compartir y tener tus eventos respaldados en cada dispositivo donde inicies sesión.';

  @override
  String get accountSignInPremium =>
      'Con sesión iniciada, tabs.cam Premium lee tus escaneos como tablaturas en texto, transcritas en la nube mientras se sincronizan, y te graba tocando con Cam.';

  @override
  String get accountSignInWithGoogle => 'Iniciar sesión con Google';

  @override
  String accountRole(String role) {
    return 'Rol: $role';
  }

  @override
  String get accountSyncNow => 'Sincronizar ahora';

  @override
  String get accountSignOut => 'Cerrar sesión';

  @override
  String get accountSignOutNote =>
      'Al cerrar sesión, tus eventos se quedan en este dispositivo.';

  @override
  String get accountChecking => 'Verificando…';

  @override
  String get accountRolePremium => 'Premium';

  @override
  String get accountRoleFree => 'Gratis';

  @override
  String get accountRoleFreeUnchecked => 'Gratis (no se pudo verificar)';

  @override
  String get accountSyncOff => 'Sin sincronizar';

  @override
  String get accountSyncing => 'Sincronizando…';

  @override
  String get accountSyncFailed => 'Falló la sincronización';

  @override
  String accountSyncedAt(String time) {
    return 'Sincronizado a las $time';
  }

  @override
  String get accountSynced => 'Sincronizado';

  @override
  String accountSyncUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subidos',
      one: '1 subido',
    );
    return '$_temp0';
  }

  @override
  String accountSyncDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count descargados',
      one: '1 descargado',
    );
    return '$_temp0';
  }

  @override
  String accountSyncFailedHttp(String status) {
    return 'Falló la sincronización (HTTP $status)';
  }

  @override
  String accountSyncFailedBecause(String reason) {
    return 'Falló la sincronización: $reason';
  }

  @override
  String get accountSignInAgainToSync =>
      'Inicia sesión de nuevo para sincronizar';

  @override
  String accountSyncClockOff(int minutes) {
    return 'El reloj de este dispositivo tiene $minutes min de diferencia: ajústalo a la hora correcta para sincronizar';
  }

  @override
  String get accountSignInAgain => 'Inicia sesión de nuevo';

  @override
  String get accountPremiumCheckFailed => 'No se pudo verificar Premium';

  @override
  String get accountPremiumCheckFailedNow =>
      'No se pudo verificar Premium en este momento';

  @override
  String get accountPremiumTitle => 'tabs.cam Premium';

  @override
  String get accountPremiumActive =>
      'Las tablaturas en texto y Cam son tuyos: tus escaneos se transcriben en la nube mientras se sincronizan, y la tablatura en texto aparece sola en el evento.';

  @override
  String accountPremiumUntil(String date) {
    return 'Premium hasta el $date.';
  }

  @override
  String accountPremiumOffer(String email) {
    return 'Lee tus escaneos como tablaturas en texto, transcritas automáticamente en la nube, y grábate tocando con Cam. US\$10 al mes o US\$100 al año: suscríbete con $email.';
  }

  @override
  String get accountPremiumUpgrade => 'Mejorar';

  @override
  String get accountPremiumVoucher => 'Canjear un cupón';

  @override
  String get accountPremiumCheckAgain => 'Verificar de nuevo';

  @override
  String get premiumSignInToSubscribe =>
      'Inicia sesión y luego suscríbete a tabs.cam Premium desde tu perfil.';

  @override
  String get premiumTextFeature =>
      'Texto es parte de tabs.cam Premium: tus escaneos leídos como una tablatura en texto que puedes editar, copiar, verificar, descargar y seguir mientras tocas. Con Premium se transcriben en la nube mientras se sincronizan, con más precisión que en el teléfono.';

  @override
  String get premiumCamFeature =>
      'Cam es parte de tabs.cam Premium: grábate tocando con la tablatura bajo la cámara, una línea a la vez, que pasa con una tecla, un pedal o un gesto de la cabeza; reproduce cada toma con la tablatura pasando como pasó.';

  @override
  String get premiumSamplePreview =>
      'Una vista previa con una tablatura de ejemplo';

  @override
  String get homePremiumBanner =>
      'Las tablaturas en texto y Cam son funciones de tabs.cam Premium.';

  @override
  String eventPremiumTool(String feature) {
    return '$feature: tabs.cam Premium';
  }

  @override
  String accountPremiumCouldntOpen(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get accountPeopleCanEdit => 'Puede editar';

  @override
  String get accountPeopleReadOnly => 'Puede ver y añadir';

  @override
  String get accountSignInToShare => 'Inicia sesión para compartir';

  @override
  String get accountSignInAgainToShare =>
      'Inicia sesión de nuevo para compartir';

  @override
  String accountShareFailedHttp(String status) {
    return 'Falló al compartir (HTTP $status)';
  }

  @override
  String get accountShareLink => 'Enlace';

  @override
  String get accountShareLinkNeedsSync =>
      'Requiere iniciar sesión y sincronizar con la nube';

  @override
  String get accountShareLinkDetail =>
      'Abre esta captura en tabs.cam, para ti y las personas con quienes se comparte';

  @override
  String get accountSharePdf => 'PDF';

  @override
  String get accountSharePdfHidden =>
      'La tablatura en texto y los enlaces (las fotos y escaneos están ocultos)';

  @override
  String get accountSharePdfDetail =>
      'Todas las fotos y escaneos en un PDF, más la tablatura en texto y los enlaces';

  @override
  String get accountShareText => 'Texto';

  @override
  String get accountShareTextDetail =>
      'La tablatura en texto y los enlaces, como texto simple';

  @override
  String get accountShareTextNone =>
      'Aún no hay tablatura en texto: se lee después de cada captura';

  @override
  String get accountShareFiles => 'Archivos';

  @override
  String get accountShareFilesHidden =>
      'Un zip con los videos, grabaciones, PDF, la tablatura en texto y los enlaces (las fotos y escaneos están ocultos)';

  @override
  String get accountShareFilesDetail =>
      'Un zip con todo: fotos, escaneos, videos, grabaciones, PDF, la tablatura en texto y los enlaces';

  @override
  String accountShareFailed(String error) {
    return 'No se pudo compartir: $error';
  }

  @override
  String get accountExportLinks => 'Enlaces';

  @override
  String get accountSignInNotSetUp =>
      'El inicio de sesión no está configurado en esta versión.';

  @override
  String accountGoogleUnavailable(String reason) {
    return 'El inicio de sesión con Google no está disponible: $reason';
  }

  @override
  String get eventCouldntAdd => 'No se pudo agregar';

  @override
  String eventSkippedFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no son fotos ni videos, así que no se agregaron.',
      one: '1 archivo no es una foto ni un video, así que no se agregó.',
    );
    return '$_temp0';
  }

  @override
  String get eventAddedHidden =>
      'Agregado. Las imágenes están ocultas en esta captura.';

  @override
  String get eventUpgrade => 'Mejorar';

  @override
  String get eventNotNow => 'Ahora no';

  @override
  String get eventNothingToRead =>
      'Nada que leer: agrega un escaneo, una foto o un PDF.';

  @override
  String get eventReadingTab => 'Leyendo la tablatura…';

  @override
  String get eventInCloud =>
      'Transcribiendo en la nube: de 1 a 3 minutos por página. El texto aparecerá aquí cuando termine, aunque salgas.';

  @override
  String get eventNoTab =>
      'No se encontró tablatura en las páginas. Escanea más cerca y con la hoja más plana.';

  @override
  String get eventWriteTab => 'Escríbela tú';

  @override
  String get eventCouldntSave => 'No se pudo guardar';

  @override
  String get eventReadAgain => 'Leer de nuevo';

  @override
  String get eventRescanTitle => '¿Reescanear las páginas?';

  @override
  String get eventRescanBody =>
      'Cada foto y PDF se lee de nuevo. Si se encuentra una tablatura, reemplaza el texto actual, aunque lo hayas editado; si no, el texto se conserva.';

  @override
  String eventRescanned(String time) {
    return 'Páginas leídas de nuevo en $time.';
  }

  @override
  String eventRescanKept(String time, String reason) {
    return 'Páginas leídas de nuevo en $time. $reason Se conservó el texto.';
  }

  @override
  String get eventReadFailed => 'No se pudo leer la tablatura.';

  @override
  String get eventReadUnsupported =>
      'Para leer tablaturas necesitas la app de Android o iOS, o tabs.cam Premium.';

  @override
  String get eventReadNeedsSignIn =>
      'Para leer tablaturas tienes que iniciar sesión.';

  @override
  String get eventSignIn => 'Iniciar sesión';

  @override
  String get eventNoTextYet => 'Todavía no hay texto.';

  @override
  String get eventNotReadYet => 'Todavía no se leyó.';

  @override
  String get eventRead => 'Leer';

  @override
  String get eventKeepOnePage =>
      'Una captura compartida conserva al menos un archivo: solo su dueño elimina la captura.';

  @override
  String eventDeleteLastFile(String name) {
    return '\"$name\" es su único archivo, así que la captura se va con él, a Eliminados en la pestaña Perfil: puedes restaurarla allí hasta que la borres para siempre.';
  }

  @override
  String get eventRename => 'Cambiar nombre';

  @override
  String get eventClone => 'Clonar';

  @override
  String get eventShare => 'Compartir';

  @override
  String get eventFiles => 'Archivos';

  @override
  String eventFilePage(int number) {
    return 'Página $number';
  }

  @override
  String eventFileVideo(int number) {
    return 'Video $number';
  }

  @override
  String eventFilePdf(int number) {
    return 'PDF $number';
  }

  @override
  String eventFileRecording(int number) {
    return 'Grabación $number';
  }

  @override
  String get eventText => 'Texto';

  @override
  String get eventAdd => 'Agregar';

  @override
  String get eventRotate => 'Rotar';

  @override
  String get eventCouldntRotate => 'No se pudo rotar';

  @override
  String get eventDelete => 'Eliminar';

  @override
  String get eventDeleteFile => 'Eliminar archivo';

  @override
  String get eventDownload => 'Descargar';

  @override
  String get eventDownloadAll => 'Descargar todo';

  @override
  String get eventCouldntDownload => 'No se pudo descargar';

  @override
  String get eventFileMore => 'Más';

  @override
  String get eventCouldntDelete => 'No se pudo eliminar';

  @override
  String get eventReorder => 'Reordenar';

  @override
  String get eventCouldntReorder => 'No se pudo reordenar';

  @override
  String get eventViewOriginal => 'Original';

  @override
  String get eventViewScan => 'Escaneo';

  @override
  String get eventFilterTab => 'Tab';

  @override
  String get eventAddScan => 'Escanear páginas';

  @override
  String get eventAddScanDetail => 'Más páginas de tablatura, con la cámara';

  @override
  String get eventAddLibrary => 'Fotos y videos';

  @override
  String get eventAddLibraryDetail => 'De tu galería de fotos';

  @override
  String get eventAddFiles => 'Archivos';

  @override
  String get eventAddFilesDetail => 'Archivos de imagen, video, audio y PDF';

  @override
  String get eventAddLink => 'Enlace';

  @override
  String get eventAddLinkDetail =>
      'Una clase, una grabación, la canción en línea';

  @override
  String eventSharedBy(String owner, String access) {
    return 'Compartido por $owner · $access';
  }

  @override
  String get eventReadOnly => 'Solo lectura · Lo que añadas va a tu copia';

  @override
  String get eventByLink => 'Abierta por su enlace · Solo lectura';

  @override
  String linkTabImporting(String site) {
    return 'Importando la página de $site…';
  }

  @override
  String linkTabImported(String site) {
    return 'La página de $site se añadió como PDF, para leer su tablatura.';
  }

  @override
  String linkTabPremium(String site) {
    return 'Enlace añadido. En la web, importar la página de $site requiere tabs.cam Premium.';
  }

  @override
  String linkTabFailed(String site) {
    return 'Enlace añadido. No se pudo importar la página de $site.';
  }

  @override
  String get linkSignIn => 'Iniciar sesión';

  @override
  String get linkOpening => 'Abriendo la captura…';

  @override
  String get linkTryAgain => 'Reintentar';

  @override
  String get linkUnavailable =>
      'No se puede abrir esta captura. Puede que el enlace esté mal, que su dueño la haya borrado o que no tengas conexión.';

  @override
  String eventAddedToCopy(String title) {
    return 'Añadido a tu copia, \"$title\"';
  }

  @override
  String eventEditOnCopy(String title) {
    return 'El editor se abre en tu copia, \"$title\"';
  }

  @override
  String eventCamOnCopy(String title) {
    return 'Cam graba en tu copia, \"$title\"';
  }

  @override
  String eventClonedAs(String title) {
    return 'Clonado como \"$title\"';
  }

  @override
  String eventCouldntClone(String error) {
    return 'No se pudo clonar: $error';
  }

  @override
  String get eventName => 'Nombre';

  @override
  String get eventStudy => 'Estudio';

  @override
  String get eventStudyHelp => 'Opcional: agrupa capturas relacionadas';

  @override
  String get eventCancel => 'Cancelar';

  @override
  String get eventSave => 'Guardar';

  @override
  String get eventGateReadTabTitle => 'Inicia sesión para leer tablaturas';

  @override
  String get eventGateReadTabDetail =>
      'Para convertir una tablatura en texto tienes que iniciar sesión.';

  @override
  String get eventGateShareTitle => 'Inicia sesión para compartir';

  @override
  String get eventGateShareDetail =>
      'Para compartir tienes que iniciar sesión.';

  @override
  String eventGateBody(String detail) {
    return '$detail Sin iniciar sesión, puedes seguir escaneando y agregando a tus capturas; se quedan en este dispositivo.';
  }

  @override
  String get eventSignInGoogle => 'Iniciar sesión con Google';

  @override
  String get eventNoCamera => 'No se encontró ninguna cámara.';

  @override
  String get eventCameraNotAllowed =>
      'La cámara no está permitida: deja que tabs.cam la use en la configuración del sitio del navegador.';

  @override
  String eventCameraFailed(String error) {
    return 'Falló la cámara: $error';
  }

  @override
  String eventCouldntTakePicture(String error) {
    return 'No se pudo tomar la foto: $error';
  }

  @override
  String eventDiscardPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count páginas',
      one: '1 página',
    );
    return '¿Descartar $_temp0?';
  }

  @override
  String get eventKeepScanning => 'Seguir escaneando';

  @override
  String get eventDiscard => 'Descartar';

  @override
  String get eventScanTitle => 'Escanear';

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
  String get eventFlipCamera => 'Cambiar cámara';

  @override
  String get eventCam => 'Cámara';

  @override
  String get camRec => 'Grabar';

  @override
  String get camStop => 'Detener';

  @override
  String get camRecKey => 'Grabar (.)';

  @override
  String get camStopKey => 'Detener · nueva toma (/ o ,) · repetir (.)';

  @override
  String get camRedo => 'Repetir';

  @override
  String get camRedoTip =>
      'Repetir (.): descartar esta toma y grabarla de nuevo desde el principio, primero sus 2 s de cuenta previa';

  @override
  String get camNewTake => 'Nueva toma';

  @override
  String get camNewTakeTip =>
      'Nueva toma (/ o ,): guardar esta toma y grabar la siguiente desde el principio, primero sus 2 s de cuenta previa';

  @override
  String get camNewTakeIdleTip =>
      'Nueva toma (/ o ,): grabar una toma con la canción desde el principio, primero sus 2 s de cuenta previa';

  @override
  String get camMicChoose => 'Micrófono';

  @override
  String get camMicLevel =>
      'Nivel del micrófono: toca para ajustar el volumen de entrada';

  @override
  String get camMicGain => 'Volumen de entrada';

  @override
  String camMicGainDb(String db) {
    return '$db dB';
  }

  @override
  String get camMicGainReset => 'Restablecer';

  @override
  String get camMicHeading => 'Grabar con';

  @override
  String get camMicDefault => 'Micrófono predeterminado';

  @override
  String get camMicBuiltIn => 'Micrófono del teléfono';

  @override
  String camMicUnnamed(int n) {
    return 'Micrófono $n';
  }

  @override
  String camMicFailed(String name) {
    return 'No se pudo abrir $name: las tomas se graban con el micrófono predeterminado.';
  }

  @override
  String get camPlay => 'Reproducir';

  @override
  String get camHideTab => 'Ocultar tablatura';

  @override
  String get camShowTab => 'Mostrar tablatura';

  @override
  String get camAutoPass => 'Paso automático';

  @override
  String get camAutoPassOn =>
      'Paso automático activado: la tablatura avanza sola donde la pasaste en la canción';

  @override
  String get camAutoPassOff =>
      'Paso automático desactivado: la tablatura avanza solo cuando la pasas, y no se graban pasos de frase';

  @override
  String get camPrevious => 'Frase anterior (↑)';

  @override
  String get camNext => 'Frase siguiente (↓)';

  @override
  String get camNoTab =>
      'Aún no hay tablatura en texto: lee la tablatura de la captura para tocar con ella.';

  @override
  String camTake(String time) {
    return 'Toma $time';
  }

  @override
  String camSaved(String name) {
    return '$name añadida a la captura';
  }

  @override
  String camCouldntRecord(String error) {
    return 'No se pudo grabar: $error';
  }

  @override
  String get camTakeDiscarded => 'Toma descartada: grabándola de nuevo';

  @override
  String get camConvertingTake =>
      'Guardando la toma para que se reproduzca en cualquier navegador…';

  @override
  String camTakeNotH264(String reason) {
    return 'La toma se guardó tal como la grabó la cámara, y algunos navegadores no la reproducen: $reason';
  }

  @override
  String get camNoSound =>
      'Sin sonido no se graba la toma: permite el micrófono para este sitio, o conecta uno, y pulsa Grabar de nuevo.';

  @override
  String camTakeNoSound(String reason) {
    return 'La toma se guardó sin su sonido: $reason';
  }

  @override
  String camTakeSoundWarning(String reason) {
    return 'Revisa el sonido de la toma: $reason';
  }

  @override
  String get camAlong => 'Tocar junto con un archivo';

  @override
  String get camAlongHide => 'Ocultar los archivos para tocar junto';

  @override
  String get camAlongTitle => 'Tocar junto';

  @override
  String get camAlongTakes => 'Tomas';

  @override
  String get camAlongToday => 'Hoy';

  @override
  String get camAlongYesterday => 'Ayer';

  @override
  String get camAlongPdfs => 'Seguir un PDF';

  @override
  String camAlongDelete(String name) {
    return 'Eliminar $name';
  }

  @override
  String camSavedPruned(String name) {
    return '$name añadida a la captura; las tomas más antiguas fueron a Eliminados';
  }

  @override
  String camAlongKeep(String name) {
    return 'Guardar $name: no irá a Eliminados con las tomas antiguas';
  }

  @override
  String camAlongKept(String name) {
    return '$name guardada: toca para que se vaya con las tomas antiguas';
  }

  @override
  String get camAlongKeepMenu =>
      'Cuántas tomas guardar: al guardar nuevas, las más antiguas van a Eliminados; las que guardas se quedan';

  @override
  String camAlongKeepLast(int count) {
    return 'Guardar las últimas $count';
  }

  @override
  String get camAlongKeepAll => 'Guardarlas todas';

  @override
  String camAlongKeepLastShort(int count) {
    return 'Últimas $count';
  }

  @override
  String get camAlongKeepAllShort => 'Todas';

  @override
  String camAlongEdit(String name) {
    return 'Editar $name';
  }

  @override
  String get camAlongPdfShow => 'Mostrar el PDF junto a la cámara';

  @override
  String get camAlongPdfHide => 'Ocultar el PDF';

  @override
  String get camAlongFollow => 'Seguir una página o un PDF';

  @override
  String get camAlongPageShow => 'Mostrar la página al lado';

  @override
  String get camAlongPageHide => 'Ocultar la página';

  @override
  String get camAlongTextShow => 'Mostrar el texto al lado';

  @override
  String get camAlongTextHide => 'Ocultar el texto';

  @override
  String get camAlongPlay => 'Reproducir (espacio)';

  @override
  String get camAlongPause => 'Pausa (espacio)';

  @override
  String get camAlongRestart => 'Volver al inicio (0)';

  @override
  String get camAlongBack => 'Atrás 10 segundos (←)';

  @override
  String get camAlongForward => 'Adelante 10 segundos (→)';

  @override
  String get camAlongCountInOn =>
      'Cuenta previa activada: 2 segundos de silencio antes de sonar';

  @override
  String get camAlongCountInOff => 'Cuenta previa desactivada: suena enseguida';

  @override
  String get camAlongRepeatOn =>
      'Repetir activado: vuelve a empezar al terminar';

  @override
  String get camAlongRepeatOff => 'Repetir desactivado';

  @override
  String camAlongSection(String start, String end) {
    return 'Sección $start–$end';
  }

  @override
  String get camAlongSectionStart => 'Empezar la sección aquí';

  @override
  String get camAlongSectionEnd => 'Terminar la sección aquí';

  @override
  String get camAlongSectionClear => 'Reproducir todo';

  @override
  String get camAlongPhrasesClear =>
      'Borrar los pasos de frase marcados en la barra';

  @override
  String get camAlongSpeed =>
      'Velocidad: más lento a la izquierda, más rápido a la derecha';

  @override
  String get camAlongSpeedNormal => 'Velocidad normal (1×)';

  @override
  String get camAlongSlower => 'Más lento (5 % menos)';

  @override
  String get camAlongFaster => 'Más rápido (5 % más)';

  @override
  String get camAlongStop => 'Detener';

  @override
  String get camHeadsOn =>
      'Gestos de cabeza activados: asiente hacia arriba o a la derecha para la línea siguiente, hacia abajo o a la izquierda para la anterior';

  @override
  String get camHeadsOff => 'Gestos de cabeza desactivados';

  @override
  String get camNotAllowed =>
      'La cámara o el micrófono no están permitidos: deja que tabs.cam los use en la configuración.';

  @override
  String get eventDone => 'Listo';

  @override
  String get eventTakePicture => 'Tomar una foto';

  @override
  String get eventChoosePhotos => 'Elegir fotos';

  @override
  String get homeTabHome => 'Inicio';

  @override
  String get homeTabCapture => 'Capturar';

  @override
  String get homeTabProfile => 'Perfil';

  @override
  String homeSignedInAs(String identity) {
    return 'Sesión iniciada como $identity';
  }

  @override
  String get homeLinkNotHere => 'Esa captura no está en este dispositivo.';

  @override
  String get homeLinkSignIn =>
      'Inicia sesión (Perfil) para abrir la captura de este enlace.';

  @override
  String get homeLinkNotShared =>
      'Esa captura no está compartida contigo. Pídele a su dueño que la comparta con tu correo electrónico.';

  @override
  String homeSaved(String title, String contents) {
    return 'Se guardó \"$title\" ($contents)';
  }

  @override
  String get homeOpen => 'Abrir';

  @override
  String homeScanFailed(String error) {
    return 'No se pudo escanear: $error';
  }

  @override
  String get scanCameraNotAllowed =>
      'la cámara no está permitida. Deja que tabs.cam la use en la configuración.';

  @override
  String homeAddFailed(String error) {
    return 'No se pudo agregar: $error';
  }

  @override
  String homeSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no son fotos ni videos, así que no se agregaron.',
      one: '1 archivo no es una foto ni un video, así que no se agregó.',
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
      other: '$count videos',
      one: '1 video',
    );
    return '$_temp0';
  }

  @override
  String homeAudio(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grabaciones',
      one: '1 grabación',
    );
    return '$_temp0';
  }

  @override
  String homePdfs(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count PDF',
      one: '1 PDF',
    );
    return '$_temp0';
  }

  @override
  String homeLinks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count enlaces',
      one: '1 enlace',
    );
    return '$_temp0';
  }

  @override
  String get homeScan => 'Escanear';

  @override
  String get homeScanDetail =>
      'Con la cámara: se detecta la página, se endereza y se limpia, y puedes tomar varias seguidas.';

  @override
  String get homeAdd => 'Agregar';

  @override
  String get homeAddPhotos => 'Fotos y videos';

  @override
  String get homeAddPhotosDetail => 'De tu galería';

  @override
  String get homeAddFiles => 'Archivos';

  @override
  String get homeAddFilesDetail => 'Archivos de imagen y video';

  @override
  String get homeAddLink => 'Enlace';

  @override
  String get homeAddLinkDetail =>
      'Una lección, una pista de acompañamiento, un video';

  @override
  String get homeAddSearch => 'Buscar';

  @override
  String get homeAddSearchDetail => 'Videos, tabs y capturas de una canción';

  @override
  String get homeNoSignIn =>
      'El inicio de sesión no está configurado en esta versión: tus eventos se quedan en este dispositivo.';

  @override
  String get homeAbout => 'Acerca de';

  @override
  String get homeDevelopmentBuild => '(versión de desarrollo)';

  @override
  String get homeAboutDetail =>
      'Escanea tablaturas de guitarra, léelas como texto y compártelas.';

  @override
  String get homeLicenses => 'Licencias';

  @override
  String get homeLibraryMine => 'Mis capturas';

  @override
  String get homeLibraryMineEmpty =>
      'Todavía no tienes nada propio: ve a Capturar para agregar algo.';

  @override
  String get homeLibraryShared => 'Compartido conmigo';

  @override
  String get homeSearch => 'Buscar capturas';

  @override
  String get homeSearchClear => 'Borrar búsqueda';

  @override
  String get homeSort => 'Ordenar por';

  @override
  String get homeSortLeastOpened => 'Abiertas hace más tiempo';

  @override
  String get homeSortRecentlyOpened => 'Abiertas recientemente';

  @override
  String get homeSortNewest => 'Más nuevas primero';

  @override
  String get homeSortOldest => 'Más antiguas primero';

  @override
  String get homeSortTitle => 'Título';

  @override
  String get homeSortArtist => 'Artista';

  @override
  String homeSearchNone(String query) {
    return 'Ninguna captura coincide con “$query”';
  }

  @override
  String get homeLibraryEmpty => 'Aún no hay tablaturas';

  @override
  String get homeLibraryLoading => 'Cargando tus capturas…';

  @override
  String get homeLibraryLoadFailed => 'No se pudieron cargar tus capturas';

  @override
  String get homeLibraryTryAgain => 'Reintentar';

  @override
  String get homeLibraryEmptyDetail =>
      'Ve a Capturar para escanear una tablatura con la cámara (se detecta la página, se endereza y se limpia por ti), o para agregar fotos, videos, archivos y enlaces.';

  @override
  String homeLibraryRemoveTitle(String title) {
    return '¿Quitar \"$title\"?';
  }

  @override
  String homeLibraryRemoveBody(String owner) {
    return 'Sale de tu biblioteca. $owner lo conserva y puede volver a compartirlo contigo.';
  }

  @override
  String get homeLibraryCancel => 'Cancelar';

  @override
  String get homeLibraryRemove => 'Quitar';

  @override
  String homeLibraryRemoveFailed(String error) {
    return 'No se pudo quitar: $error';
  }

  @override
  String homeLibraryDeleteTitle(String title) {
    return '¿Eliminar \"$title\"?';
  }

  @override
  String get homeLibraryDeleteBody =>
      'Va a Eliminados, en la pestaña Perfil, con sus archivos y su tablatura en texto: puedes restaurarla allí hasta que la borres para siempre.';

  @override
  String get homeLibraryDelete => 'Eliminar';

  @override
  String get homeLibraryImagesHidden => 'imágenes ocultas';

  @override
  String get homeLibraryText => 'texto';

  @override
  String homeLibrarySharedBy(String owner) {
    return 'compartido por $owner';
  }

  @override
  String get homeLibraryMore => 'Más';

  @override
  String get homeLibraryRename => 'Renombrar';

  @override
  String get homeLibraryShare => 'Compartir';

  @override
  String get homeLibraryClone => 'Clonar';

  @override
  String get homeMaintenanceDefault =>
      'Lo sentimos, tabs.cam está en mantenimiento. Vuelve a intentarlo más tarde.';

  @override
  String get textViewTabCopied => 'Tablatura copiada';

  @override
  String get textViewPutCursorOnFret =>
      'Pon el cursor sobre un número de traste';

  @override
  String get textViewFixPremium => 'Arreglar es parte de tabs.cam Premium';

  @override
  String get textViewUpgrade => 'Mejorar';

  @override
  String get textViewFixSignIn => 'Vuelve a iniciar sesión para usar Arreglar';

  @override
  String get textViewFixUnavailable => 'Arreglar aún no está disponible';

  @override
  String get textViewCheckFailed =>
      'No se pudo verificar en línea ahora. Inténtalo más tarde.';

  @override
  String get textViewTextChanged =>
      'El texto cambió mientras tanto: toca Arreglar de nuevo';

  @override
  String get textViewTabMatches =>
      'La tablatura coincide con la encontrada en línea';

  @override
  String get textViewTabNotFound =>
      'No se encontró la tablatura de esta canción en línea';

  @override
  String textViewApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count correcciones aplicadas',
      one: '1 corrección aplicada',
    );
    return '$_temp0';
  }

  @override
  String get textViewCopy => 'Copiar';

  @override
  String get textViewColumns => 'Columnas';

  @override
  String get textViewColumnsTip =>
      'Columnas: mostrar la tablatura en dos columnas, dividida por la mitad';

  @override
  String get textViewColumnsOn => 'Columnas: volver a una columna, para editar';

  @override
  String get textViewNotesTip =>
      'Notas: mostrar la nota de cada traste, según la afinación de la cuerda';

  @override
  String get textViewNotesOn =>
      'Intervalos: mostrar el intervalo de cada nota desde la raíz de su acorde, en números romanos';

  @override
  String get textViewIntervalsOn => 'Intervalos: volver a los trastes';

  @override
  String get textViewZoomReset => 'Volver al tamaño normal';

  @override
  String get textViewFix => 'Arreglar';

  @override
  String get textViewRescan => 'Reescanear';

  @override
  String get textViewRescanTip => 'Leer de nuevo la tablatura de las páginas';

  @override
  String get textViewRescanVerified =>
      'El texto está verificado: desmarca Verificado para reescanear';

  @override
  String get textViewRescanning => 'Escaneando de nuevo las páginas…';

  @override
  String get textViewLookingOnline =>
      'Buscando la tablatura de la canción en línea…';

  @override
  String get textViewCorrect => 'Verificado';

  @override
  String get textViewMarkedCorrect => 'Verificado: el evento abre en su texto';

  @override
  String get textViewMarkCorrect => 'Marcar la lectura como verificada';

  @override
  String get textViewFretDown =>
      'Bajar traste (las notas seleccionadas, o el número bajo el cursor)';

  @override
  String get textViewFretUp =>
      'Subir traste (las notas seleccionadas, o el número bajo el cursor)';

  @override
  String get textViewNoteUp =>
      'Nota una cuerda arriba (las notas seleccionadas, o la del cursor; da la vuelta)';

  @override
  String get textViewNoteDown =>
      'Nota una cuerda abajo (las notas seleccionadas, o la del cursor; da la vuelta)';

  @override
  String get textViewPutCursorOnNote =>
      'Pon el cursor en una nota de una cuerda';

  @override
  String get textViewNoStringFree =>
      'Ninguna otra cuerda tiene sitio para esta nota ahí';

  @override
  String get textViewBar =>
      'Barra de compás: una | en todas las cuerdas en el cursor, o en las líneas seleccionadas';

  @override
  String get textViewSpacer =>
      'Espaciador: un - en cada línea de la frase en el cursor, o en las líneas seleccionadas';

  @override
  String get textViewEndsLast =>
      'Terminar juntas en el último final: las líneas de cada frase (o las seleccionadas) se alargan hasta la más larga';

  @override
  String get textViewEndsFirst =>
      'Terminar juntas en el primer final: las líneas de cada frase (o las seleccionadas) se cortan en la más corta, sin cortar notas';

  @override
  String get textViewPutCursorOnString =>
      'Pon el cursor en una línea de cuerda';

  @override
  String get textViewNoStaff => 'No hay cuerdas que alinear';

  @override
  String get textViewEndsAligned => 'Todas las cuerdas ya terminan juntas';

  @override
  String get textViewNewStaff =>
      'Frase nueva: seis líneas vacías, e B G D A E, de 80 caracteres de ancho';

  @override
  String get textViewOvertypeOn =>
      'Sobrescribir: lo que escribes reemplaza caracteres, las columnas no se mueven';

  @override
  String get textViewOvertypeOff =>
      'Insertar: lo que escribes empuja la línea a la derecha';

  @override
  String get textViewVerticalOn =>
      'Selección vertical: al arrastrar se seleccionan las mismas columnas en cada línea';

  @override
  String get textViewVerticalOff =>
      'Selección por líneas: al arrastrar se selecciona el texto línea a línea';

  @override
  String textViewSelectAll(String shortcut) {
    return 'Seleccionar todo ($shortcut)';
  }

  @override
  String textViewSelectPhrase(String shortcut) {
    return 'Seleccionar la frase; otra vez, también la siguiente ($shortcut)';
  }

  @override
  String get textViewSelectionCopied => 'Selección copiada';

  @override
  String get textViewNoNotesSelected => 'No hay notas en la selección';

  @override
  String get textViewFretLimit =>
      'Una nota seleccionada no puede ir más allá: los trastes van de 0 a 99';

  @override
  String get textViewNoRoomSelected =>
      'Ninguna cuerda tiene sitio ahí para todas las notas seleccionadas';

  @override
  String get textViewSelectStrings => 'La selección no tiene líneas de cuerda';

  @override
  String get textViewNoPhrase => 'No hay ninguna frase que seleccionar';

  @override
  String get textViewNoMorePhrases => 'No hay más frases debajo';

  @override
  String get textViewNotation => 'Notación de tablatura';

  @override
  String get textViewNotationShow => 'Mostrar la notación de tablatura';

  @override
  String get textViewNotationHide => 'Ocultar la notación de tablatura';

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
  String get textViewNotationTip => 'Consejo';

  @override
  String get textViewNotationHeading1 => 'título, encabezado 1';

  @override
  String get textViewNotationHeading2 => 'encabezado 2';

  @override
  String get textViewSongDialogTitle =>
      'Arreglar con la tablatura de la canción';

  @override
  String get textViewSongLabel => 'Canción y artista';

  @override
  String get textViewSongHelper =>
      'Se busca en sitios de tablaturas para corregir la lectura';

  @override
  String get textViewCancel => 'Cancelar';

  @override
  String get textViewCheck => 'Verificar';

  @override
  String get textViewRemoved => 'eliminado';

  @override
  String get textViewPrevious => 'Anterior';

  @override
  String get textViewNext => 'Siguiente';

  @override
  String textViewPosition(int index, int total) {
    return '$index de $total';
  }

  @override
  String textViewLineColumn(int line, int column) {
    return 'Línea $line, columna $column';
  }

  @override
  String textViewLineStringColumn(int line, String string, int column) {
    return 'Línea $line ($string), columna $column';
  }

  @override
  String get textViewReject => 'Rechazar';

  @override
  String get textViewRejected => 'Rechazada';

  @override
  String get textViewAccept => 'Aceptar';

  @override
  String get textViewAccepted => 'Aceptada';

  @override
  String get textViewAll => 'Todas';

  @override
  String get textViewAcceptAll => 'Aceptar todas';

  @override
  String get textViewRejectAll => 'Rechazar todas';

  @override
  String get textViewAllMenu => 'Todas…';

  @override
  String textViewDoneCount(int decided, int total) {
    return 'Listo ($decided/$total)';
  }

  @override
  String get textViewDone => 'Listo';

  @override
  String get textViewNoTextTab => 'Aún no hay tablatura en texto';

  @override
  String get textViewHiddenNotRead =>
      'Las imágenes están ocultas y la tablatura no se ha leído.';

  @override
  String get textViewHiddenStillRead =>
      'Las imágenes están ocultas. Igual se leen: el texto aparece aquí.';

  @override
  String get textViewTextTab => 'Tablatura en texto';

  @override
  String get textViewOpen => 'Abrir';

  @override
  String textViewCouldNotOpen(String url) {
    return 'No se pudo abrir $url';
  }

  @override
  String get textViewLinkCopied => 'Enlace copiado';

  @override
  String get textViewAddLink => 'Agregar un enlace';

  @override
  String get textViewLink => 'Enlace';

  @override
  String get textViewEnterAddress => 'Ingresa una dirección web (https://…)';

  @override
  String get textViewTitleOptional => 'Título (opcional)';

  @override
  String get textViewTitleHint => 'Clase, grabación…';

  @override
  String get textViewAdd => 'Agregar';

  @override
  String get textViewCantPlay => 'Este video no se puede reproducir aquí';

  @override
  String get textViewVideo => 'Video';

  @override
  String get textViewAudio => 'Grabación';

  @override
  String get fileAudioInSidebar =>
      'Se reproduce en la barra lateral. Elige allí una página o un PDF para seguirla.';

  @override
  String get textViewCantPlayAudio =>
      'Esta grabación no se puede reproducir aquí';

  @override
  String get textViewPlay => 'Reproducir';

  @override
  String get textViewPause => 'Pausar';

  @override
  String get textViewCantShowPdf => 'Este PDF no se puede mostrar aquí';

  @override
  String get pdfZoomIn => 'Acercar';

  @override
  String get pdfZoomOut => 'Alejar';

  @override
  String get pdfTwoPagesTip => 'Dos páginas: mostrar este PDF otra vez al lado';

  @override
  String get pdfTwoPagesOn => 'Dos páginas: volver a una';

  @override
  String get homePrivacyPolicy => 'Política de privacidad';

  @override
  String get deleteAccountDone => 'Se eliminó tu cuenta de tabs.cam.';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountThisDeletes => 'Esto elimina:';

  @override
  String get deleteAccountEvents =>
      'Todos tus eventos, en la nube y en este dispositivo.';

  @override
  String get deleteAccountShares =>
      'Lo que compartiste: las personas con quienes compartiste capturas las pierden.';

  @override
  String get deleteAccountSharedWithYou =>
      'Las capturas compartidas contigo: dejan de aparecer aquí.';

  @override
  String get deleteAccountCantUndo => 'No se puede deshacer.';

  @override
  String get deleteAccountGoogleKept => 'Tu cuenta de Google no se elimina.';

  @override
  String get deleteAccountPremiumWeb =>
      'Una suscripción a tabs.cam Premium no se cancela: cancélala en Substack, donde te suscribiste.';

  @override
  String get deleteAccountOtherDevices =>
      'Si tabs.cam tiene la sesión iniciada en tus otros dispositivos, cierra sesión allí primero para que no vuelvan a subir sus eventos.';

  @override
  String get deleteAccountCancel => 'Cancelar';

  @override
  String get deleteAccountButton => 'Eliminar cuenta';

  @override
  String deleteAccountCouldnt(String error) {
    return 'No se pudo eliminar tu cuenta: $error';
  }

  @override
  String get deleteAccountDeleting => 'Eliminando tu cuenta';

  @override
  String get deleteAccountDeleted => 'Cuenta eliminada';

  @override
  String get deleteAccountNotDeleted => 'La cuenta no se eliminó';

  @override
  String get deleteAccountClose => 'Cerrar';

  @override
  String get deleteAccountTryAgain => 'Reintentar';

  @override
  String get deleteAccountStepCloud => 'Eliminando tus archivos en la nube…';

  @override
  String deleteAccountStepCloudCount(int done, int total) {
    return 'Eliminando tus archivos en la nube ($done de $total)…';
  }

  @override
  String get deleteAccountStepShares => 'Eliminando lo que compartiste…';

  @override
  String get deleteAccountStepDevice =>
      'Eliminando tus eventos en este dispositivo…';

  @override
  String deleteAccountStepDeviceCount(int done, int total) {
    return 'Eliminando tus eventos en este dispositivo ($done de $total)…';
  }

  @override
  String get deleteAccountStepSignOut => 'Cerrando sesión…';

  @override
  String get deleteAccountSignInAgain =>
      'Inicia sesión de nuevo para eliminar tu cuenta.';

  @override
  String get deleteAccountSignedOutMeanwhile =>
      'Cerraste sesión antes de que se eliminara tu cuenta. Tus archivos en la nube se eliminaron; inicia sesión y elimínala de nuevo para terminar.';

  @override
  String deleteAccountSharesFailed(String reason) {
    return 'Tus archivos en la nube se eliminaron, pero no lo que compartiste: $reason. Elimina tu cuenta de nuevo para terminar.';
  }

  @override
  String get deleteAccountSignInAgainShort => 'inicia sesión de nuevo';

  @override
  String deleteAccountSharesFailedBecause(String error) {
    return 'Tus archivos en la nube se eliminaron, pero no lo que compartiste ($error). Elimina tu cuenta de nuevo para terminar.';
  }

  @override
  String deleteAccountLeftHere(String error) {
    return 'Tu cuenta se eliminó y se cerró tu sesión, pero algunos eventos de este dispositivo no se pudieron eliminar ($error): elimínalos desde Inicio.';
  }

  @override
  String deleteAccountSomeFiles(int failed, int total) {
    return 'No se pudieron eliminar $failed de $total archivos en la nube. No se eliminó nada más y tu sesión sigue iniciada: inténtalo de nuevo.';
  }

  @override
  String get deleteAccountKeptAppearing =>
      'Siguieron apareciendo archivos en tu carpeta de la nube mientras se vaciaba. No se eliminó nada más: inténtalo de nuevo.';

  @override
  String deleteAccountFilesHttp(int status) {
    return 'No se pudieron eliminar tus archivos en la nube (HTTP $status). No se eliminó nada más: inténtalo de nuevo.';
  }

  @override
  String deleteAccountFilesCognito(String type) {
    return 'No se pudieron eliminar tus archivos en la nube ($type). No se eliminó nada: inténtalo de nuevo.';
  }

  @override
  String deleteAccountFilesError(String error) {
    return 'No se pudieron eliminar tus archivos en la nube ($error). No se eliminó nada más: inténtalo de nuevo.';
  }

  @override
  String get accountPremiumNeedsGoogle =>
      'Premium requiere iniciar sesión con Google';

  @override
  String get accountSignInWithApple => 'Iniciar sesión con Apple';

  @override
  String get accountAppleSignInFailed => 'No se pudo iniciar sesión con Apple';

  @override
  String get accountAppleSignInExpired =>
      'Tu sesión de Apple expiró: inicia sesión de nuevo.';

  @override
  String get accountSessionEnded =>
      'Se cerró tu sesión (una semana sin usar tabs.cam, o terminó en otro lugar): vuelve a entrar.';

  @override
  String get accountAppleUnavailable =>
      'Iniciar sesión con Apple no está disponible en este dispositivo.';

  @override
  String accountPrivateEmail(String provider) {
    return 'ID de $provider (correo privado)';
  }

  @override
  String get profileLinkedAccounts => 'Cuentas vinculadas';

  @override
  String get profileLinkedIntro =>
      'Cualquiera de estas cuentas llega a las mismas capturas, y el perfil tiene los roles de todas.';

  @override
  String get profileOwner => 'Principal';

  @override
  String get profileThisAccount => 'Esta cuenta';

  @override
  String get profileUnlink => 'Desvincular';

  @override
  String get profileLinkAnother => 'Vincular otra cuenta';

  @override
  String get profileGetCode => 'Obtener un código';

  @override
  String get profileCodeHow =>
      'En 10 minutos, inicia sesión con la otra cuenta e ingresa este código en Cuentas vinculadas.';

  @override
  String get profileCopyCode => 'Copiar el código';

  @override
  String get profileHaveCode =>
      '¿Tienes un código de tu otra cuenta? Ingrésalo para vincular esta cuenta a ella.';

  @override
  String get profileCodeLabel => 'Código de vinculación';

  @override
  String get profileLinkThis => 'Vincular esta cuenta';

  @override
  String get profileLinkThisNote =>
      'Esta cuenta pasa a usar el perfil y las capturas de la otra cuenta.';

  @override
  String get profileCodeWrong =>
      'Ese código es incorrecto, ya se usó o expiró.';

  @override
  String get profileCantLink =>
      'Esta cuenta no se puede vincular: tiene capturas propias en la nube u otras cuentas vinculadas.';

  @override
  String get profileTooManyTries =>
      'Demasiados intentos: espera un minuto e inténtalo de nuevo.';

  @override
  String profileLinkFailed(String error) {
    return 'No se pudo vincular: $error';
  }

  @override
  String profileLinked(String profileId) {
    return 'Vinculada: esta cuenta ahora usa el perfil $profileId';
  }

  @override
  String profileId(String profileId) {
    return 'Perfil: $profileId';
  }

  @override
  String profileRoles(String roles) {
    return 'Roles: $roles';
  }

  @override
  String get profileNotOwner =>
      'Solo la cuenta principal del perfil puede eliminarlo. Para salir, desvincula esta cuenta en Cuentas vinculadas.';

  @override
  String accountSignedInWith(String provider) {
    return 'Sesión iniciada con $provider';
  }

  @override
  String get accountDeleteNote =>
      'Elimina tus eventos en la nube y en este dispositivo, y lo que compartiste.';

  @override
  String get homeAddDocument => 'Documento';

  @override
  String get homeAddDocumentDetail => 'Archivos PDF';

  @override
  String get eventAddDocument => 'Documento';

  @override
  String get eventAddDocumentDetail => 'Archivos PDF';

  @override
  String get eventRenameFile => 'Cambiar nombre del archivo';

  @override
  String get eventFileDetails => 'Detalles';

  @override
  String get eventLinkCopied => 'Enlace copiado';

  @override
  String get textViewFixLinedUp =>
      'Tablatura alineada: las barras y el final de cada cuerda coinciden';

  @override
  String get textViewFixAlreadyLinedUp =>
      'Las cuerdas de la tablatura ya están alineadas';

  @override
  String get textViewFixLinedUpPremium =>
      'Tablatura alineada. Revisarla con la canción en línea es parte de tabs.cam Premium.';

  @override
  String get welcomeBody =>
      'Escanea tablaturas de guitarra, léelas como texto y compártelas. Inicia sesión para empezar: tus capturas quedan en cada dispositivo donde inicies sesión.';

  @override
  String get dropFilesToAdd => 'Suelta los archivos para agregarlos';

  @override
  String get deleteAccountAppleCanceled =>
      'Se borraron tus archivos en la nube, pero no tu cuenta: se canceló la confirmación de Apple. Vuelve a borrar tu cuenta para terminar.';

  @override
  String get deleteAccountAppleOtherId =>
      'Ese es otro Apple ID: confirma con el Apple ID con el que iniciaste sesión.';

  @override
  String get eventYourFiles => 'Tus archivos';

  @override
  String eventYourFilesDetail(String owner) {
    return 'Solo tú y $owner los ven';
  }

  @override
  String eventFilesFrom(String person) {
    return 'De $person';
  }

  @override
  String get eventSomeone => 'alguien';

  @override
  String get eventPublishHint => 'Solo tú los ves hasta que los publiques';

  @override
  String get eventPublish => 'Publicar: todos lo ven';

  @override
  String get eventUnpublish => 'Publicado: toca para retirarlo';

  @override
  String get eventPublished => 'Publicado';

  @override
  String eventPublishedSnack(String name) {
    return '$name publicado: ahora todos lo ven';
  }

  @override
  String get eventCouldntPublish => 'No se pudo publicar';

  @override
  String get emailSignInButton => 'Entrar con email';

  @override
  String get emailSignInTitle => 'Entrar con email';

  @override
  String get emailSignInIntro =>
      'Escribe tu dirección de email: te enviaremos un código para entrar. Sin contraseña.';

  @override
  String get emailSignInAddress => 'Dirección de email';

  @override
  String get emailSignInSend => 'Enviar código';

  @override
  String emailSignInSent(String email) {
    return 'Enviamos un código a $email. Escríbelo aquí, o toca el enlace del email.';
  }

  @override
  String get emailSignInCode => 'Código';

  @override
  String get emailSignInVerify => 'Entrar';

  @override
  String get emailSignInResend => 'Enviar un código nuevo';

  @override
  String get emailSignInOther => 'Usar otra dirección';

  @override
  String get emailSignInBadAddress => 'Eso no es una dirección de email.';

  @override
  String get emailSignInBadCode =>
      'Ese código no es correcto o caducó: revísalo o envía uno nuevo.';

  @override
  String get emailSignInTooMany =>
      'Demasiados intentos: espera unos minutos y vuelve a intentarlo.';

  @override
  String emailSignInFailed(String error) {
    return 'No se pudo entrar: $error';
  }

  @override
  String get emailSignInExpired =>
      'Tu sesión con email caducó: vuelve a entrar.';

  @override
  String get emailSignInUnavailable =>
      'Entrar con email no está configurado en esta versión.';

  @override
  String get ownTabsNote =>
      'tabs.cam es para músicos que practican con sus propias tablaturas. Agrega solo lo que tengas derecho a usar: tablaturas que escribiste, las de tu profesor, las que compraste o las de libre uso.';

  @override
  String get installTitle => 'Instala la app en tu teléfono';

  @override
  String get installIntro =>
      'tabs.cam todavía no está en las tiendas de apps. Instálala en tu teléfono desde GitHub:';

  @override
  String get installIphone => 'iPhone';

  @override
  String get installAndroid => 'Android';

  @override
  String get installIphoneTitle => 'Instalar en iPhone';

  @override
  String get installIphoneSteps =>
      'Un iPhone solo instala apps de la App Store o firmadas por un desarrollador de Apple, y la versión de GitHub no está firmada. Compílala en una Mac con Xcode y Flutter, firmada con tu propia cuenta de Apple (sirve una gratuita):\n\n1. Descarga el código de tabs.cam de GitHub y configura tu equipo de Apple, como dice la guía.\n2. Conecta el iPhone a la Mac por USB y activa el Modo de desarrollador (Configuración → Privacidad y seguridad → Modo de desarrollador).\n3. Compila e instala la versión con el comando de la guía. Se instala sobre tabs.cam y conserva tus eventos.\n4. La primera vez, confía en el desarrollador en el iPhone: Configuración → General → VPN y gestión de dispositivos.\n\nCon una cuenta de Apple gratuita, la app deja de abrir a los 7 días: vuelve a instalarla.';

  @override
  String get installAndroidTitle => 'Instalar en Android';

  @override
  String get installAndroidSteps =>
      '1. En el teléfono, abre la última versión de tabs.cam en GitHub (el botón de abajo).\n2. En Assets, toca el archivo que termina en -android.apk para descargarlo.\n3. Abre el archivo descargado. La primera vez, Android te pide permitir que el navegador instale apps: permítelo (Ajustes → Apps → Acceso especial de apps → Instalar apps desconocidas).\n4. Toca Instalar, o Actualizar si tabs.cam ya está instalada. Actualizar conserva tus eventos.\n\nEntrar con Google todavía no funciona en estas versiones.';

  @override
  String get installOpenRelease => 'Abrir la versión en GitHub';

  @override
  String get installOpenGuide => 'Abrir la guía en GitHub';

  @override
  String get dictionary => 'Diccionario';

  @override
  String get dictionaryHint => 'Escribe lo que quieras';

  @override
  String get dictionaryChord => 'Acorde';

  @override
  String get dictionaryScale => 'Escala';

  @override
  String dictionaryWriteChord(String frets) {
    return 'Escribir $frets en el texto';
  }

  @override
  String dictionaryWriteScale(String scale) {
    return 'Escribir $scale en el texto';
  }

  @override
  String dictionaryPin(String name) {
    return 'Fijar $name en esta captura';
  }

  @override
  String dictionaryUnpin(String name) {
    return 'Desfijar $name';
  }

  @override
  String get dictionaryPinned => 'Fijados';

  @override
  String dictionaryLookUp(String name) {
    return 'Consultar $name';
  }

  @override
  String get dictionaryWriteBusy => 'El texto no se puede cambiar ahora';

  @override
  String get dictionaryNoVoicings =>
      'No hay forma de tocarlo en cuatro trastes.';

  @override
  String dictionaryAlsoWritten(String forms) {
    return 'También se escribe $forms';
  }

  @override
  String get dictionaryHalfDiminished => 'semidisminuido';

  @override
  String get dictionaryMajorSeventh => 'séptima mayor';

  @override
  String get dictionaryMinorMajorSeventh => 'menor con séptima mayor';

  @override
  String get dictionaryDiminished => 'disminuido';

  @override
  String get dictionaryDiminishedSeventh => 'séptima disminuida';

  @override
  String get dictionaryAugmented => 'aumentado';

  @override
  String get dictionarySymbols => 'Símbolos de acordes';

  @override
  String get dictionarySymbolsTyping =>
      'Para escribirlos: en un teléfono, mantén pulsada la o para ø y º; en un Mac, ⌥O escribe ø, ⌥J ∆ y ⌥0 º. O escribe las letras (m7b5, maj7 o ^7, dim u o, aug) o el nombre (semidisminuido).';

  @override
  String dictionaryYouTube(String query) {
    return 'No es un acorde ni una escala: “$query” en YouTube y Cifra Club.';
  }

  @override
  String get dictionarySearchYouTube => 'Buscar en YouTube';

  @override
  String get dictionaryYouTubeSearching => 'Buscando en YouTube…';

  @override
  String get dictionaryYouTubeNone => 'YouTube no encontró videos.';

  @override
  String get dictionaryYouTubeFailed =>
      'No se pudieron cargar los resultados de YouTube.';

  @override
  String get dictionaryYouTubeOpen => 'Abrir en YouTube';

  @override
  String get dictionaryAddLink => 'Añadir a la captura';

  @override
  String get dictionaryNewCapture => 'Nueva captura con esto';

  @override
  String get dictionaryLinkAdded => 'Enlace añadido a la captura';

  @override
  String get dictionaryLinkThere => 'Ese enlace ya está en la captura';

  @override
  String get dictionaryCifraClub => 'Tablaturas en Cifra Club';

  @override
  String get dictionaryCifraClubSearching => 'Buscando en Cifra Club…';

  @override
  String get dictionaryCifraClubNone => 'Cifra Club no encontró tablaturas.';

  @override
  String get dictionaryCifraClubFailed =>
      'No se pudieron cargar los resultados de Cifra Club.';

  @override
  String get dictionaryCifraClubOpen => 'Abrir en Cifra Club';

  @override
  String dictionaryFret(int fret) {
    return '$fretº';
  }

  @override
  String get dictionaryScaleMajor => 'mayor';

  @override
  String get dictionaryScaleMinor => 'menor';

  @override
  String get dictionaryScaleHarmonicMinor => 'menor armónica';

  @override
  String get dictionaryScaleMelodicMinor => 'menor melódica';

  @override
  String get dictionaryScaleMajorPentatonic => 'pentatónica mayor';

  @override
  String get dictionaryScaleMinorPentatonic => 'pentatónica menor';

  @override
  String get dictionaryScaleBlues => 'blues';

  @override
  String get dictionaryScaleMajorBlues => 'blues mayor';

  @override
  String get dictionaryScaleDorian => 'dórica';

  @override
  String get dictionaryScalePhrygian => 'frigia';

  @override
  String get dictionaryScaleLydian => 'lidia';

  @override
  String get dictionaryScaleMixolydian => 'mixolidia';

  @override
  String get dictionaryScaleLocrian => 'locria';

  @override
  String get dictionaryScalePhrygianDominant => 'frigia dominante';

  @override
  String get dictionaryScaleLydianDominant => 'lidia dominante';

  @override
  String get dictionaryScaleHarmonicMajor => 'mayor armónica';

  @override
  String get dictionaryScaleDoubleHarmonic => 'doble armónica';

  @override
  String get dictionaryScaleWholeTone => 'de tonos enteros';

  @override
  String get dictionaryScaleDiminished => 'disminuida';

  @override
  String get dictionaryScaleDominantDiminished => 'disminuida dominante';

  @override
  String get dictionaryScaleChromatic => 'cromática';

  @override
  String get videoEditTool => 'Editar';

  @override
  String get videoEditNotHere => 'Aquí no se pueden editar videos';

  @override
  String videoEditKeep(String start, String end) {
    return 'Conservar $start–$end';
  }

  @override
  String get videoEditTrimStart => 'Empezar aquí';

  @override
  String get videoEditTrimEnd => 'Terminar aquí';

  @override
  String get videoEditSpaceKey => 'espacio';

  @override
  String get videoEditToStart => 'Al inicio (Inicio)';

  @override
  String get videoEditToEnd => 'Al final (Fin)';

  @override
  String get videoEditPickTrack => 'Elegir una pista';

  @override
  String get videoEditChangeTrack => 'Cambiar';

  @override
  String get videoEditTrackFile => 'Un archivo de sonido…';

  @override
  String get videoEditTrackWith => 'La pista empieza con el video';

  @override
  String videoEditTrackAfter(String time) {
    return 'La pista empieza $time después del video';
  }

  @override
  String videoEditTrackBefore(String time) {
    return 'La pista empieza $time antes del video';
  }

  @override
  String get dictionaryHide => 'Ocultar el diccionario';

  @override
  String get dictionaryToBottom => 'Mostrar el diccionario abajo';

  @override
  String get dictionaryToSide => 'Mostrar el diccionario al lado';

  @override
  String get videoEditTrackBar =>
      'A lo largo del video: arrástrala para moverla, sus extremos para recortarla';

  @override
  String videoEditCutStartAt(String time) {
    return 'Inicio $time';
  }

  @override
  String videoEditCutEndAt(String time) {
    return 'Fin $time';
  }

  @override
  String get videoEditStartEarlier => 'Empezar 0,05 s antes';

  @override
  String get videoEditStartLater => 'Empezar 0,05 s después';

  @override
  String get videoEditEndEarlier => 'Terminar 0,05 s antes';

  @override
  String get videoEditEndLater => 'Terminar 0,05 s después';

  @override
  String get videoEditTrackEarlier => '0,05 s antes';

  @override
  String get videoEditTrackLater => '0,05 s después';

  @override
  String videoEditTrackVolumeLevel(int percent) {
    return '$percent %';
  }

  @override
  String videoEditTrackUsed(String start, String end) {
    return 'Se usa $start–$end de la pista';
  }

  @override
  String get videoEditPickSong => 'Elegir una canción';

  @override
  String get videoEditSongWith => 'La canción empieza con el video';

  @override
  String videoEditSongAfter(String time) {
    return 'La canción empieza $time después del video';
  }

  @override
  String videoEditSongBefore(String time) {
    return 'La canción empieza $time antes del video';
  }

  @override
  String get videoEditSongLined => 'Alineada como sonó mientras grababas';

  @override
  String get videoEditSongLinedSound => 'Alineada por su sonido en la toma';

  @override
  String get videoEditCutToSong => 'Cortar a la canción';

  @override
  String get videoEditCutToSongTip =>
      'Conserva la toma desde donde empieza la canción hasta donde termina';

  @override
  String videoEditSongLinedLater(String time) {
    return 'Alineada como se grabó, movida $time más tarde';
  }

  @override
  String videoEditSongLinedEarlier(String time) {
    return 'Alineada como se grabó, movida $time antes';
  }

  @override
  String videoEditSongUsed(String start, String end) {
    return 'Se usa $start–$end de la canción';
  }

  @override
  String get videoEditLaneTake => 'Toma';

  @override
  String get videoEditLaneSong => 'Canción';

  @override
  String get videoEditLaneVideo => 'Sonido del video';

  @override
  String get videoEditLaneTrack => 'Pista';

  @override
  String get videoEditAddSong => 'Añadir una canción';

  @override
  String get videoEditAddTrack => 'Añadir una pista';

  @override
  String get videoEditRemoveSong => 'Quitar';

  @override
  String videoEditLaneVolume(String lane) {
    return 'Volumen ($lane)';
  }

  @override
  String videoEditLaneMute(String lane) {
    return 'Silenciar ($lane)';
  }

  @override
  String videoEditLaneUnmute(String lane) {
    return 'Activar el sonido ($lane)';
  }

  @override
  String get videoEditTakeBar =>
      'Todo el video, con la parte conservada resaltada: arrastra sus extremos para recortarlo, y ambos sonidos con él';

  @override
  String get videoEditKeptStart => 'Inicio de la parte conservada';

  @override
  String get videoEditKeptEnd => 'Fin de la parte conservada';

  @override
  String get videoEditRuler =>
      'Dónde está la vista previa: toca o arrastra para ir a otro punto';

  @override
  String get videoEditAbout => 'Sobre la edición';

  @override
  String get eventPlayLink => 'Reproducir en una pestaña nueva';

  @override
  String get eventPlayFile => 'Abrir para tocar';

  @override
  String get videoEditKept =>
      'Tu edición se guarda mientras la haces y se reproduce con el video; Descargar crea un archivo con ella.';

  @override
  String get videoEditReset => 'Restablecer';

  @override
  String get videoEditDownload => 'Descargar';

  @override
  String get videoEditDownloadMore => 'Más descargas';

  @override
  String videoEditDownloadVideo(String format) {
    return 'El video ($format)';
  }

  @override
  String videoEditDownloadSilent(String format) {
    return 'El video sin sonido ($format)';
  }

  @override
  String videoEditDownloadSound(String format) {
    return 'Solo el sonido ($format)';
  }

  @override
  String get videoEditDownloadParts => 'Los archivos por separado (ZIP)';

  @override
  String get videoEditDownloading => 'Creando el archivo…';

  @override
  String get videoEditCouldntDownload => 'No se pudo crear el archivo';

  @override
  String get videoEditOnTheVideo => 'En el video';

  @override
  String get videoEditLayerTab => 'Tablatura';

  @override
  String get videoEditLayerTabAbout =>
      'La tablatura abajo, como se mostraba al grabar';

  @override
  String get videoEditTabInPicture =>
      'Esta toma tiene la tablatura en la imagen';

  @override
  String get videoEditTabNotKept =>
      'Esta toma es de una versión anterior: no se puede dibujar su tablatura encima';

  @override
  String get videoEditLayerTitle => 'Título';

  @override
  String get videoEditTitleEdit => 'Editar el título';

  @override
  String get videoEditTitleAbout =>
      'Arriba a la izquierda · los primeros y los últimos 15 s';

  @override
  String get videoEditTitleLine1 => 'Primera línea';

  @override
  String get videoEditTitleLine2 => 'Segunda línea';

  @override
  String get videoEditTitleCapture => 'Usar el nombre de la captura';

  @override
  String get videoEditTitleOff => 'Sin título';

  @override
  String get videoEditLayerWatermark => 'Marca de agua';

  @override
  String videoEditWatermarkAbout(String text) {
    return '«$text», en letra pequeña, abajo a la derecha';
  }

  @override
  String get videoEditWatermarkLocked => 'Premium quita la marca de agua';

  @override
  String get videoEditFades => 'Fundidos';

  @override
  String get videoEditFadesAbout =>
      'El video desde y hacia negro, con los dos sonidos';

  @override
  String get videoEditMaster => 'Máster';

  @override
  String get videoEditMasterAbout => 'Los dos sonidos juntos, hasta el 200 %';

  @override
  String get videoEditFadeIn => 'Fundido de entrada';

  @override
  String get videoEditFadeOut => 'Fundido de salida';

  @override
  String videoEditFadeSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String get videoEditFadesOff => 'Sin fundidos';

  @override
  String get videoEditTabStyle => 'Estilo de la tablatura';

  @override
  String get videoEditTabStyleAbout => 'Cómo se ve la tablatura sobre el video';

  @override
  String get videoEditTabStyleEdit => 'Cambiar cómo se ve la tablatura';

  @override
  String get videoEditTabSize => 'Tamaño';

  @override
  String get videoEditTabBackground => 'Fondo';

  @override
  String get videoEditTabColors => 'Colores';

  @override
  String videoEditTabPercent(int percent) {
    return '$percent %';
  }

  @override
  String get videoEditTabColorsDark => 'Blanco sobre negro';

  @override
  String get videoEditTabColorsGold => 'Dorado sobre negro';

  @override
  String get videoEditTabColorsPrimary => 'Ámbar sobre negro';

  @override
  String get videoEditTabColorsSecondary => 'Arena sobre negro';

  @override
  String get videoEditTabAlign => 'Alineación';

  @override
  String get videoEditTabAlignLeft => 'Izquierda';

  @override
  String get videoEditTabAlignCenter => 'Centro';

  @override
  String get videoEditTabAlignRight => 'Derecha';

  @override
  String get videoEditTabStyleReset => 'Estilo predeterminado';

  @override
  String get videoEditPictureSmaller => 'Tablatura más pequeña';

  @override
  String get videoEditPictureLarger => 'Tablatura más grande';

  @override
  String get videoEditPictureResize =>
      'Arrastra hacia arriba o abajo para cambiar el tamaño de la tablatura';

  @override
  String get videoEditPictureHideTab => 'Ocultar la tablatura';

  @override
  String get videoEditPictureHideTitle => 'Ocultar el título';

  @override
  String get videoEditPictureHideWatermark => 'Ocultar la marca de agua';

  @override
  String get metronome => 'Metrónomo';

  @override
  String get metronomeHide => 'Ocultar el metrónomo';

  @override
  String get metronomeSlower => 'Más lento';

  @override
  String get metronomeFaster => 'Más rápido';

  @override
  String get metronomeTimeSignature => 'Compás';

  @override
  String get metronomeEighths =>
      'Cada clic es una corchea; el primero de cada grupo se acentúa.';

  @override
  String get metronomeStart => 'Iniciar';

  @override
  String get metronomeStop => 'Detener';

  @override
  String metronomeFailed(String error) {
    return 'El metrónomo no puede sonar aquí: $error';
  }

  @override
  String get deleteDontAskAgain => 'No volver a preguntar';

  @override
  String get deleteAskTitle => 'Preguntar antes de eliminar';

  @override
  String get deleteAskOn =>
      'Eliminar una captura o un archivo pregunta antes, en este dispositivo.';

  @override
  String get deleteAskOff =>
      'Algunas eliminaciones ocurren de inmediato, sin preguntar. Actívalo para que vuelva a preguntar.';

  @override
  String get trashTitle => 'Eliminados';

  @override
  String get trashEmpty =>
      'Nada eliminado. Lo que elimines queda aquí hasta que lo borres para siempre.';

  @override
  String trashSummary(String items) {
    return '$items, guardados hasta que los borres para siempre.';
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
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$_temp0';
  }

  @override
  String get trashShow => 'Mostrar';

  @override
  String get trashPurge => 'Borrar para siempre';

  @override
  String get trashPurgeTitle => '¿Borrar para siempre todo lo eliminado?';

  @override
  String get trashPurgeBody =>
      'Las capturas y los archivos eliminados se borran para siempre, en todos los dispositivos y en la nube. No se puede deshacer.';

  @override
  String get trashPurged => 'Borrado para siempre';

  @override
  String trashCouldntPurge(String error) {
    return 'No se pudo borrar para siempre: $error';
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
    return 'Archivos eliminados de \"$title\"';
  }

  @override
  String trashDeletedOn(String date) {
    return 'Eliminada el $date';
  }

  @override
  String deletedItem(String name) {
    return '\"$name\" eliminado: restáuralo desde Perfil hasta que lo borres para siempre';
  }

  @override
  String get deleteUndo => 'Deshacer';

  @override
  String get camNotReadable =>
      'La cámara no arranca: otra app puede estar usándola (Teams, Zoom, la app Cámara). Ciérrala y vuelve a intentarlo, o cambia de cámara.';

  @override
  String get camTryAgain => 'Reintentar';

  @override
  String get videoEditLaneChannels => 'Canales';

  @override
  String get videoEditChannelsStereo => 'Estéreo';

  @override
  String get videoEditChannelsStereoTip => 'Como se grabó';

  @override
  String get videoEditChannelsLeft => 'Izquierdo';

  @override
  String get videoEditChannelsLeftTip => 'El canal izquierdo en ambos lados';

  @override
  String get videoEditChannelsRight => 'Derecho';

  @override
  String get videoEditChannelsRightTip => 'El canal derecho en ambos lados';

  @override
  String get videoEditChannelsMono => 'Mono';

  @override
  String get videoEditChannelsMonoTip =>
      'Ambos canales mezclados, en ambos lados';

  @override
  String get videoEditLaneBalance => 'Balance';

  @override
  String get videoEditBalanceCentre => 'Centro';

  @override
  String get videoEditStereoPreviewNote =>
      'La descarga tiene los canales y el balance; la vista previa reproduce el sonido como se grabó.';

  @override
  String get videoEditStemsSplit => 'Separar en instrumentos';

  @override
  String get videoEditStemsTip =>
      'Una separación aproximada por ahora: el bajo por debajo de 200 Hz, la batería por encima de 4 kHz, la voz en el centro de la mezcla y el resto a los lados.';

  @override
  String get videoEditStemVocals => 'Voz';

  @override
  String get videoEditStemDrums => 'Batería';

  @override
  String get videoEditStemBass => 'Bajo';

  @override
  String get videoEditStemOther => 'Otros';

  @override
  String get videoEditStemsPreviewNote =>
      'La descarga tiene los niveles de los instrumentos; la vista previa reproduce el sonido como se grabó.';

  @override
  String videoEditBalanceLeft(int percent) {
    return 'I $percent';
  }

  @override
  String videoEditBalanceRight(int percent) {
    return 'D $percent';
  }

  @override
  String get keysHelp => 'Atajos de teclado';

  @override
  String get keysHelpTooltip => 'Atajos de teclado (H)';

  @override
  String get keysTab => 'Pasar la tablatura';

  @override
  String get keysNextPhrase =>
      'Frase siguiente (también con un pedal pasapáginas)';

  @override
  String get keysPreviousPhrase =>
      'Frase anterior (también ←, si no suena nada)';

  @override
  String get keysTakes => 'Tomas';

  @override
  String get keysRetake =>
      'Empezar una toma con la canción desde el principio; grabando, descartar la toma y grabarla de nuevo';

  @override
  String get keysCut =>
      'Empezar una toma con la canción desde el principio; grabando, guardar la toma y empezar la siguiente, la canción otra vez desde el principio';

  @override
  String get keysPlayAlongCam =>
      'Tocar junto (con la barra lateral abierta; ↑ y ↓ pasan la tablatura)';

  @override
  String get keysPlayAlongPlayer =>
      'Tocar junto (con la barra lateral abierta)';

  @override
  String get keysPlayPause => 'Reproducir o pausar la canción';

  @override
  String get keysRestart => 'Volver al principio, con la cuenta';

  @override
  String get keysSkip => '10 segundos atrás o adelante';

  @override
  String get keysPreview => 'Vista previa';

  @override
  String get keysPlayPausePreview => 'Reproducir o pausar la vista previa';

  @override
  String get keysToStart =>
      'Al principio de la parte guardada (otra vez: del video)';

  @override
  String get keysToEnd => 'Al final de la parte guardada (otra vez: del video)';

  @override
  String get keysStepTenth => 'Una décima de segundo atrás o adelante';

  @override
  String get keysStepSecond => 'Un segundo atrás o adelante';

  @override
  String get keysGeneral => 'En todas partes';

  @override
  String get keysShowHelp => 'Mostrar u ocultar estos atajos';

  @override
  String get keysInFields =>
      'Al escribir en un campo, las teclas escriben como siempre.';

  @override
  String get keySpace => 'Espacio';

  @override
  String get keyAnyKey => 'Cualquier tecla';

  @override
  String get keyBackspace => 'Retroceso';

  @override
  String get keyPageUp => 'Re Pág';

  @override
  String get keyHome => 'Inicio';

  @override
  String get keyEnd => 'Fin';

  @override
  String get keyShift => 'Mayús';

  @override
  String get keysTextView => 'En la vista de texto';

  @override
  String get keysSelectAll => 'Seleccionar todo el texto';

  @override
  String get keysSelectPhrase =>
      'Seleccionar la frase del cursor; otra vez, también la siguiente';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keysController => 'Mando de juego';

  @override
  String get buttonCross => 'Equis';

  @override
  String get buttonCircle => 'Círculo';

  @override
  String get buttonSquare => 'Cuadrado';

  @override
  String get buttonTriangle => 'Triángulo';

  @override
  String get buttonDpad => 'Cruceta';

  @override
  String get videoEditDelay => 'Retraso';

  @override
  String get videoEditDelayHint =>
      'Para corregir el retraso de un altavoz o auriculares Bluetooth, milisegundo a milisegundo.';

  @override
  String videoEditDelayEarlier(int ms) {
    return '$ms ms antes';
  }

  @override
  String videoEditDelayLater(int ms) {
    return '$ms ms después';
  }

  @override
  String get videoEditDelayType => 'Escribe el retraso';

  @override
  String get videoEditDelayTitle => 'Retraso de la canción';

  @override
  String get videoEditDelayHelp => 'Milisegundos: + después, − antes';

  @override
  String get videoEditDelaySet => 'Aplicar';

  @override
  String get videoEditAutoAlign => 'Auto-alinear';

  @override
  String get videoEditAutoAlignTip =>
      'Busca dónde se alinea la canción con la toma: por sus sonidos, o con auriculares por una grabación de la parte que tocas, o por el ritmo';

  @override
  String get videoEditAutoAlignTrackTip =>
      'Busca dónde se alinea la pista con el video, por sus sonidos, o por el ritmo';

  @override
  String videoEditAlignListening(int done, int total) {
    return 'Escuchando… $done de $total';
  }

  @override
  String get videoEditAlignedSync =>
      'Encontrada por su sonido en la toma, y alineada ahí';

  @override
  String videoEditAlignedLater(int ms) {
    return 'Alineada por el sonido: movida $ms ms más tarde';
  }

  @override
  String videoEditAlignedEarlier(int ms) {
    return 'Alineada por el sonido: movida $ms ms antes';
  }

  @override
  String get videoEditAlignedSame => 'Alineada por el sonido: ya estaba ahí';

  @override
  String videoEditAlignedRoughLater(int ms, int spread) {
    return 'Alineada por el sonido, más o menos: movida $ms ms más tarde; sus partes difieren $spread ms';
  }

  @override
  String videoEditAlignedRoughEarlier(int ms, int spread) {
    return 'Alineada por el sonido, más o menos: movida $ms ms antes; sus partes difieren $spread ms';
  }

  @override
  String videoEditAlignedRhythmLater(int ms) {
    return 'Alineada por el ritmo: movida $ms ms más tarde (podría estar un tiempo corrida)';
  }

  @override
  String videoEditAlignedRhythmEarlier(int ms) {
    return 'Alineada por el ritmo: movida $ms ms antes (podría estar un tiempo corrida)';
  }

  @override
  String get videoEditAlignedRhythmSame =>
      'Alineada por el ritmo: ya estaba ahí (podría estar un tiempo corrida)';

  @override
  String videoEditAlignedGuideLater(String guide, int ms) {
    return 'Alineada por lo que tocas, con «$guide»: movida $ms ms más tarde';
  }

  @override
  String videoEditAlignedGuideEarlier(String guide, int ms) {
    return 'Alineada por lo que tocas, con «$guide»: movida $ms ms antes';
  }

  @override
  String videoEditAlignedGuideSame(String guide) {
    return 'Alineada por lo que tocas, con «$guide»: ya estaba ahí';
  }

  @override
  String get videoEditAlignNotFound =>
      'No se encontró la canción en el sonido de la toma, ni por el ritmo: acerca el zoom y arrástrala bajo la toma, o muévela de oído';

  @override
  String get videoEditAlignNotFoundTrack =>
      'No se encontró la pista en el sonido del video, ni por el ritmo: acerca el zoom y arrástrala, o muévela de oído';

  @override
  String get videoEditAlignUnread => 'Los sonidos no se pudieron leer aquí';

  @override
  String videoEditSongOut(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'speaker': 'el altavoz',
      'wired': 'auriculares con cable',
      'bluetooth': 'Bluetooth',
      'usb': 'un dispositivo USB',
      'airplay': 'AirPlay',
      'other': 'otra salida',
    });
    return 'Sonó por $_temp0';
  }

  @override
  String videoEditSongOutLatency(int ms) {
    return '; el dispositivo indicó $ms ms';
  }

  @override
  String get videoEditSongOutChanged => '; la salida cambió durante la toma';

  @override
  String videoEditOutName(String route) {
    String _temp0 = intl.Intl.selectLogic(route, {
      'wired': 'estos auriculares',
      'bluetooth': 'este dispositivo Bluetooth',
      'usb': 'este dispositivo USB',
      'other': 'esta salida',
    });
    return '$_temp0';
  }

  @override
  String videoEditSongDelayRemember(String delay, String output) {
    return 'Recordar $delay para $output';
  }

  @override
  String videoEditSongDelayForget(String output) {
    return 'Olvidar el retraso de $output';
  }

  @override
  String videoEditSongDelayKept(String output) {
    return 'Guardado para $output: sus tomas se abren con este retraso';
  }

  @override
  String get downloadSettings => 'Ajustes de descarga';

  @override
  String get downloadSettingsHide => 'Ocultar los ajustes de descarga';

  @override
  String get sidebarPlayAlong => 'Tocar junto';

  @override
  String get sidebarDownload => 'Descarga';

  @override
  String get sidebarHide => 'Ocultar la barra lateral';

  @override
  String get downloadTabCam =>
      'La descarga de una toma se ajusta mientras se edita: lo que va sobre el video, cómo suena y su canción.';

  @override
  String get videoEditMore => 'Más';

  @override
  String get videoEditMainAdd => 'Tocar junto con una canción…';

  @override
  String get videoEditMainPlay => 'Reproducir la canción';

  @override
  String get videoEditMainPause => 'Pausar la canción';

  @override
  String get videoEditMainBar =>
      'La canción con la que tocas: tócala o arrástrala para ir ahí';

  @override
  String get videoEditRecBar =>
      'La toma que se graba: dónde suena la canción en ella';

  @override
  String get videoEditRecTake => 'La toma: dónde acompañó a la canción';

  @override
  String get videoEditRecUnplaced => 'La toma: no fue con esta canción';

  @override
  String get videoEditRecPlay => 'Reproducir la toma';

  @override
  String get videoEditRecStop => 'Detener la toma';

  @override
  String get videoEditRecEdit => 'Editar la toma';

  @override
  String get videoEditRecOver => 'Grabar sobre este';

  @override
  String get shareWhoCanOpen => 'Quién puede abrirla';

  @override
  String get sharePublic => 'Pública';

  @override
  String get sharePublicDetail =>
      'Cualquiera puede encontrarla, en el diccionario de tabs.cam y en los buscadores, y abrirla. Haz pública solo lo que tengas derecho a compartir.';

  @override
  String get shareUnlisted => 'No listada';

  @override
  String get shareUnlistedDetail => 'Cualquiera con el enlace puede abrirla.';

  @override
  String get sharePrivate => 'Privada';

  @override
  String get sharePrivateDetail =>
      'Solo tú puedes abrirla, aunque tengan el enlace.';

  @override
  String get shareDone => 'Listo';

  @override
  String get linkPrivate =>
      'Esta captura es privada: solo su dueño puede abrirla.';

  @override
  String get dictionaryPublic => 'Públicas en tabs.cam';

  @override
  String get dictionaryPublicOpen => 'Abrir en tabs.cam';

  @override
  String get dictionaryMine => 'Mis capturas';

  @override
  String get dictionaryMineOpen => 'Abrir la captura';
}
