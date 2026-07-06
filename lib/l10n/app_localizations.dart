import 'package:flutter/material.dart';

enum AppLanguage { id, en }

extension AppLanguageX on AppLanguage {
  String get code => this == AppLanguage.id ? 'id' : 'en';
  Locale get locale => Locale(code);

  static AppLanguage fromCode(String? code) =>
      code == 'en' ? AppLanguage.en : AppLanguage.id;
}

/// All user-facing strings for ID / EN toggle.
class AppLocalizations {
  final AppLanguage appLanguage;

  const AppLocalizations(this.appLanguage);

  bool get isId => appLanguage == AppLanguage.id;

  // ---- Auth ----
  String get welcomeBack => isId ? 'Selamat datang kembali' : 'Welcome back';
  String get email => 'Email';
  String get password => isId ? 'Kata sandi' : 'Password';
  String get signIn => isId ? 'Masuk' : 'Sign in';
  String get signUpPrompt =>
      isId ? 'Belum punya akun? Daftar' : "Don't have an account? Sign up";
  String get createAccount => isId ? 'Buat akun' : 'Create account';
  String get fullName => isId ? 'Nama lengkap' : 'Full name';
  String get requiredField => isId ? 'Wajib diisi' : 'Required';
  String get invalidEmail => isId ? 'Masukkan email yang valid' : 'Enter a valid email';
  String get passwordMin => isId ? 'Minimal 6 karakter' : 'Min 6 characters';
  String get signInFailed =>
      isId ? 'Gagal masuk. Coba lagi.' : 'Sign in failed. Please try again.';
  String get signUpFailed =>
      isId ? 'Gagal daftar. Coba lagi.' : 'Sign up failed. Please try again.';

  // ---- Auth errors (Firebase) ----
  String get authWrongCredentials => isId
      ? 'Email atau kata sandi salah.'
      : 'Incorrect email or password.';
  String get authEmailInUse => isId
      ? 'Email ini sudah terdaftar. Coba masuk.'
      : 'This email is already registered. Try signing in.';
  String get authAccountDisabled => isId
      ? 'Akun ini dinonaktifkan. Hubungi admin.'
      : 'This account has been disabled.';
  String get authTooManyRequests => isId
      ? 'Terlalu banyak percobaan. Coba lagi nanti.'
      : 'Too many attempts. Please try again later.';
  String get authNotEnabled => isId
      ? 'Login email belum diaktifkan di Firebase.'
      : 'Email sign-in is not enabled in Firebase.';
  String get forgotPassword => isId ? 'Lupa kata sandi?' : 'Forgot password?';
  String get resetPasswordTitle =>
      isId ? 'Reset kata sandi' : 'Reset password';
  String get resetPasswordBody => isId
      ? 'Masukkan email akunmu. Kami akan kirim link reset kata sandi.'
      : 'Enter your account email. We will send a password reset link.';
  String get sendResetLink =>
      isId ? 'Kirim link reset' : 'Send reset link';
  String resetEmailSent(String email) => isId
      ? 'Link reset dikirim ke $email. Cek inbox (dan spam).'
      : 'Reset link sent to $email. Check your inbox (and spam).';
  String get confirmPassword =>
      isId ? 'Konfirmasi kata sandi' : 'Confirm password';
  String get passwordMismatch => isId
      ? 'Kata sandi tidak cocok.'
      : 'Passwords do not match.';
  String get resetPasswordCheckSpam => isId
      ? 'Cek folder spam/junk. Email bisa tertunda 1–5 menit.'
      : 'Check spam/junk folder. Email may take 1–5 minutes.';
  String get resetPasswordEmailOnly => isId
      ? 'Hanya untuk akun Email/Kata sandi — bukan login Google.'
      : 'Only for Email/Password accounts — not Google Sign-In.';
  String get resetPasswordExactEmail => isId
      ? 'Gunakan email yang sama persis saat mendaftar.'
      : 'Use the exact same email you used to sign up.';
  String get resetPasswordFailed => isId
      ? 'Gagal mengirim email reset. Coba lagi atau reset lewat Firebase Console.'
      : 'Could not send reset email. Try again or reset via Firebase Console.';
  String get signUpSuccess => isId
      ? 'Akun berhasil dibuat! Selamat belajar.'
      : 'Account created! Happy learning.';
  String get backToSignIn => isId ? 'Kembali ke masuk' : 'Back to sign in';
  String get showPassword => isId ? 'Tampilkan' : 'Show';
  String get hidePassword => isId ? 'Sembunyikan' : 'Hide';

  // ---- Navigation ----
  String get home => isId ? 'Beranda' : 'Home';
  String get profile => isId ? 'Profil' : 'Profile';

  // ---- Home / tracks ----
  String get pickTrack => isId ? 'Pilih Track' : 'Pick a Track';
  String get streakMessage => isId ? 'hari beruntun — terus lanjutkan!' : 'day streak — keep going!';
  String get startStreakToday => isId ? 'Mulai streak hari ini' : 'Start your streak today';

  // ---- Leaderboard ----
  String get leaderboardTitle => isId ? 'Papan peringkat' : 'Leaderboard';
  String get leaderboardCurrentStreak =>
      isId ? 'Streak aktif' : 'Active streak';
  String get leaderboardBestStreak => isId ? 'Rekor terbaik' : 'Best streak';
  String get leaderboardEmpty => isId
      ? 'Belum ada peringkat. Selesaikan latihan untuk mulai streak!'
      : 'No rankings yet. Complete an exercise to start your streak!';
  String leaderboardYourRank(int rank) =>
      isId ? 'Peringkatmu: #$rank' : 'Your rank: #$rank';
  String get noTracks => isId
      ? 'Belum ada track. Tambahkan lewat Firestore.'
      : 'No tracks yet. Add them via Firestore.';

  // ---- Continue learning ----
  String get continueLearning => isId ? 'Lanjutkan Belajar' : 'Continue Learning';
  String courseProgressPercent(int pct) =>
      isId ? '$pct% course selesai' : '$pct% course complete';

  // ---- Profile ----
  String get learningStats => isId ? 'Statistik Belajar' : 'Learning Stats';
  String get totalPoints => isId ? 'Total Poin' : 'Total Points';
  String get exercisesDone => isId ? 'Soal Selesai' : 'Exercises Done';
  String get lessonsDone => isId ? 'Lesson Selesai' : 'Lessons Done';
  String get activeCourses => isId ? 'Course Aktif' : 'Active Courses';
  String get progressPerCourse => isId ? 'Progress per Course' : 'Progress per Course';
  String get showAllProgress => isId ? 'Tampilkan semua' : 'Show all';
  String get showLessProgress => isId ? 'Tampilkan lebih sedikit' : 'Show less';
  String get bestRecord => isId ? 'Rekor terbaik' : 'Best record';
  String days(int n) => isId ? '$n hari' : '$n days';
  String pointsAndExercises(int points, int exercises) =>
      isId ? '$points poin • $exercises soal' : '$points pts • $exercises exercises';
  String get signOut => isId ? 'Keluar' : 'Sign out';

  // ---- Settings ----
  String get settings => isId ? 'Pengaturan' : 'Settings';
  String get languageLabel => isId ? 'Bahasa' : 'Language';
  String get languageIndonesian => 'Indonesia';
  String get languageEnglish => 'English';

  // ---- Admin CMS ----
  String get adminTitle => isId ? 'Admin: Kelola Konten' : 'Admin: Manage Content';
  String get adminShort => 'Admin';
  String get adminSignInRequired =>
      isId ? 'Silakan masuk terlebih dahulu.' : 'Please sign in first.';
  String get adminAccessDenied => isId
      ? 'Akses ditolak. Akun ini bukan admin.'
      : 'Access denied. This account is not an admin.';
  String get adminManageContentTooltip =>
      isId ? 'Kelola konten (Admin)' : 'Manage content (Admin)';
  String get adminNewTrack => isId ? 'Track baru' : 'New track';
  String get adminNewCourse => isId ? 'Tambah course' : 'Add course';
  String get adminNewLesson => isId ? 'Lesson baru' : 'New lesson';
  String get adminNewExercise => isId ? 'Exercise baru' : 'New exercise';
  String get adminNoTracks => isId
      ? 'Belum ada track. Tekan tombol "Track baru".'
      : 'No tracks yet. Tap "New track".';
  String get adminNoCoursesInTrack => isId
      ? 'Belum ada course di track ini.'
      : 'No courses in this track yet.';
  String get adminNoLessons => isId
      ? 'Belum ada lesson. Tekan "Lesson baru".'
      : 'No lessons yet. Tap "New lesson".';
  String get adminNoExercises => isId
      ? 'Belum ada exercise. Tekan "Exercise baru".'
      : 'No exercises yet. Tap "New exercise".';
  String adminLoadCoursesFailed(Object error) => isId
      ? 'Gagal memuat course: $error'
      : 'Failed to load courses: $error';
  String adminLoadTracksFailed(Object error) => isId
      ? 'Gagal memuat track: $error'
      : 'Failed to load tracks: $error';
  String get adminDeleteTrack => isId ? 'Hapus track?' : 'Delete track?';
  String adminDeleteTrackBody(String name) => isId
      ? 'Track "$name" akan dihapus. Course di dalamnya TIDAK otomatis terhapus — hapus manual dulu kalau perlu.'
      : 'Track "$name" will be deleted. Courses inside it are NOT removed automatically — delete them first if needed.';
  String get adminDeleteCourse => isId ? 'Hapus course?' : 'Delete course?';
  String adminDeleteCourseBody(String name) => isId
      ? 'Course "$name" dan semua lesson/exercise di dalamnya akan terhapus permanen.'
      : 'Course "$name" and all lessons/exercises inside will be permanently deleted.';
  String get adminDeleteLesson => isId ? 'Hapus lesson?' : 'Delete lesson?';
  String adminDeleteLessonBody(String name) => isId
      ? 'Lesson "$name" dan semua exercise-nya akan terhapus.'
      : 'Lesson "$name" and all its exercises will be deleted.';
  String get adminDeleteExercise => isId ? 'Hapus exercise ini?' : 'Delete this exercise?';
  String get adminDeleteTrackTooltip => isId ? 'Hapus track' : 'Delete track';
  String get adminManageLessonsTooltip => isId ? 'Kelola lesson' : 'Manage lessons';
  String get adminEditCourseTooltip => isId ? 'Edit course' : 'Edit course';
  String get adminDeleteCourseTooltip => isId ? 'Hapus course' : 'Delete course';
  String get adminCancel => isId ? 'Batal' : 'Cancel';
  String get adminDelete => isId ? 'Hapus' : 'Delete';
  String get adminSave => isId ? 'Simpan' : 'Save';
  String get adminPublished => 'Published';
  String get adminDraft => 'Draft';
  String get adminIconLabel => isId ? 'Ikon:' : 'Icon:';
  String adminLessonTitle(String courseTitle) =>
      isId ? 'Lesson: $courseTitle' : 'Lesson: $courseTitle';
  String adminExerciseTitle(String lessonTitle) =>
      isId ? 'Exercise: $lessonTitle' : 'Exercise: $lessonTitle';
  String adminLessonMeta(int order, int exerciseCount) => isId
      ? '#$order • $exerciseCount exercise'
      : '#$order • $exerciseCount exercise(s)';
  String adminExerciseMeta(String type, int points) =>
      isId ? '$type • $points poin' : '$type • $points pts';
  String adminCourseOrderStatus(int order, bool published) =>
      '#$order • ${published ? adminPublished : adminDraft}';
  String get adminRequiredIdTitle =>
      isId ? 'ID dan judul (ID) wajib diisi.' : 'ID and title (ID) are required.';
  String adminSaveFailed(Object error) =>
      isId ? 'Gagal menyimpan: $error' : 'Failed to save: $error';
  String adminTrackLabel(String trackTitle) =>
      isId ? 'Track: $trackTitle' : 'Track: $trackTitle';
  String get adminLanguageFramework =>
      isId ? 'Bahasa / Framework:' : 'Language / Framework:';
  String get adminPublishedToggle => 'Published';
  String get adminPublishedHint => isId
      ? 'Kalau dimatikan, course tidak muncul untuk learner'
      : 'When off, the course is hidden from learners';
  String get adminQuestionType => isId ? 'Tipe soal:' : 'Question type:';
  String get adminMcq => isId ? 'Pilihan Ganda' : 'Multiple choice';
  String get adminTrueFalse => isId ? 'Benar/Salah' : 'True/False';
  String get adminFillBlank => isId ? 'Isian' : 'Fill in the blank';
  String get adminAnswerOptions => isId ? 'Pilihan jawaban:' : 'Answer options:';
  String get adminAddOption => isId ? 'Tambah opsi' : 'Add option';
  String get adminFieldIndonesian => isId ? 'Bahasa Indonesia' : 'Indonesian';
  String get adminFieldEnglish => 'English';
  String get adminFieldEnOptional => isId
      ? 'Opsional — kosongkan jika belum diterjemahkan'
      : 'Optional — leave blank if not translated yet';
  String get adminTrackIdLabel =>
      isId ? 'ID (slug, contoh: data-science)' : 'ID (slug, e.g. data-science)';
  String get adminTrackTitleIdLabel => isId ? 'Judul track (ID)' : 'Track title (ID)';
  String get adminTrackTitleEnLabel => 'Track title (EN)';
  String get adminTrackDescIdLabel => isId ? 'Deskripsi singkat (ID)' : 'Short description (ID)';
  String get adminTrackDescEnLabel => 'Short description (EN)';
  String get adminDisplayOrderLabel =>
      isId ? 'Urutan tampil (1, 2, 3...)' : 'Display order (1, 2, 3...)';
  String get adminEditCourse => 'Edit Course';
  String get adminNewCourseTitle => isId ? 'Course Baru' : 'New Course';
  String get adminCourseIdLabel =>
      isId ? 'ID (slug, contoh: css-lanjutan)' : 'ID (slug, e.g. advanced-css)';
  String get adminIdImmutable =>
      isId ? 'ID tidak bisa diubah setelah dibuat' : 'ID cannot be changed after creation';
  String get adminCourseTitleLabel => isId ? 'Judul course' : 'Course title';
  String get adminCourseDescLabel => isId ? 'Deskripsi singkat' : 'Short description';
  String get adminThumbnailLabel => isId
      ? 'Thumbnail URL (opsional, boleh dikosongkan)'
      : 'Thumbnail URL (optional, can be left empty)';
  String get adminCourseOrderLabel =>
      isId ? 'Urutan dalam track (1, 2, 3...)' : 'Order in track (1, 2, 3...)';
  String get adminCourseOrderHelper => isId
      ? 'Menentukan urutan unlock berurutan'
      : 'Determines sequential unlock order';
  String get adminEditLesson => 'Edit Lesson';
  String get adminNewLessonTitle => isId ? 'Lesson Baru' : 'New Lesson';
  String get adminLessonIdLabel =>
      isId ? 'ID (slug, contoh: pengenalan-array)' : 'ID (slug, e.g. intro-arrays)';
  String get adminLessonTitleLabel => isId ? 'Judul lesson' : 'Lesson title';
  String get adminLessonOrderLabel => isId ? 'Urutan (1, 2, 3...)' : 'Order (1, 2, 3...)';
  String get adminVideoUrlLabel => isId ? 'Video URL (opsional)' : 'Video URL (optional)';
  String get adminLessonContentLabel => isId ? 'Konten (Markdown)' : 'Content (Markdown)';
  String get adminLessonContentHelper => isId
      ? 'Bisa pakai # Judul, **tebal**, `kode`, dan blok ```kode```.'
      : 'Supports # Heading, **bold**, `code`, and ```code``` blocks.';
  String get adminEditExercise => 'Edit Exercise';
  String get adminNewExerciseTitle => isId ? 'Exercise Baru' : 'New Exercise';
  String get adminExerciseIdLabel => isId ? 'ID (slug, contoh: q1)' : 'ID (slug, e.g. q1)';
  String get adminExerciseIdHelper =>
      isId ? 'Huruf kecil, angka, underscore, strip' : 'Lowercase letters, digits, underscore, hyphen';
  String get adminQuestionLabel => isId ? 'Pertanyaan' : 'Question';
  String get adminCorrectAnswerLabel => isId ? 'Jawaban benar' : 'Correct answer';
  String get adminCorrectAnswerFillHelper => isId
      ? 'Teks/angka yang dianggap benar (tidak case-sensitive)'
      : 'Text/number considered correct (case-insensitive)';
  String get adminCorrectAnswerFillEnHelper =>
      'English answer — use the same value if language-neutral (e.g. "h1", "5")';
  String get adminCorrectAnswerIdLabel => isId ? 'Jawaban benar (ID)' : 'Correct answer (ID)';
  String get adminCorrectAnswerIdHelper => isId
      ? 'Isi minimal 2 opsi jawaban (ID) terlebih dahulu'
      : 'Fill in at least 2 answer options (ID) first';
  String get adminCorrectAnswerDropdownHelper => isId
      ? 'Pilih opsi yang benar — terjemahan EN diisi otomatis jika ada'
      : 'Pick the correct option — EN translation auto-filled when available';
  String get adminExplanationLabel =>
      isId ? 'Penjelasan (opsional, tapi disarankan)' : 'Explanation (optional but recommended)';
  String get adminExplanationHelper => isId
      ? 'Ditampilkan ke learner setelah mereka menjawab'
      : 'Shown to learners after they answer';
  String get adminPointsLabel => isId ? 'Poin' : 'Points';
  String get adminOrderLabel => isId ? 'Urutan' : 'Order';
  String adminOptionN(int n) => isId ? 'Opsi $n' : 'Option $n';
  String get adminValidationExerciseRequired => isId
      ? 'ID, pertanyaan (ID), dan jawaban benar (ID) wajib diisi.'
      : 'ID, question (ID), and correct answer (ID) are required.';
  String get adminValidationIdFormat => isId
      ? 'ID hanya boleh huruf kecil, angka, underscore, dan strip (contoh: q1).'
      : 'ID may only use lowercase letters, digits, underscore, and hyphen (e.g. q1).';
  String get adminValidationMinOptions => isId
      ? 'Minimal 2 opsi jawaban (ID) harus diisi.'
      : 'At least 2 answer options (ID) are required.';
  String get adminValidationCorrectMustMatch => isId
      ? 'Jawaban benar harus salah satu opsi (ID) di atas.'
      : 'Correct answer must match one of the options (ID) above.';

  // ---- Achievements ----
  String get achievements => isId ? 'Pencapaian' : 'Achievements';
  String get allAchievements => isId ? 'Semua Pencapaian' : 'All Achievements';
  String get seeAll => isId ? 'Lihat' : 'View';
  String get all => isId ? 'Semua' : 'All';
  String get done => isId ? 'Selesai!' : 'Done!';
  String get noBadgesYet => isId
      ? 'Belum ada badge — tap + untuk lihat target pencapaian'
      : 'No badges yet — tap + to see all goals';

  String achievementTitle(String id) {
    switch (id) {
      case 'first_step':
        return isId ? 'Langkah Pertama' : 'First Step';
      case 'on_fire':
        return isId ? 'Semangat!' : 'On Fire!';
      case 'dedicated':
        return isId ? 'Rajin Belajar' : 'Dedicated';
      case 'reader':
        return isId ? 'Pembaca Aktif' : 'Active Reader';
      case 'scholar':
        return 'Scholar';
      case 'scorer':
        return isId ? 'Kolektor Poin' : 'Point Collector';
      case 'master':
        return isId ? 'Point Master' : 'Point Master';
      case 'graduate':
        return isId ? 'Lulus Course' : 'Course Graduate';
      default:
        return id;
    }
  }

  String achievementDescription(String id) {
    switch (id) {
      case 'first_step':
        return isId ? 'Selesaikan 1 soal exercise' : 'Complete 1 exercise';
      case 'on_fire':
        return isId ? 'Streak 3 hari berturut-turut' : '3-day learning streak';
      case 'dedicated':
        return isId ? 'Streak 7 hari berturut-turut' : '7-day learning streak';
      case 'reader':
        return isId ? 'Selesaikan 5 lesson' : 'Complete 5 lessons';
      case 'scholar':
        return isId ? 'Selesaikan 15 lesson' : 'Complete 15 lessons';
      case 'scorer':
        return isId ? 'Kumpulkan 50 poin' : 'Earn 50 points';
      case 'master':
        return isId ? 'Kumpulkan 200 poin' : 'Earn 200 points';
      case 'graduate':
        return isId ? 'Selesaikan 1 course 100%' : 'Complete 1 course 100%';
      default:
        return '';
    }
  }

  String achievementProgressLabel(int current, int target, bool unlocked) {
    if (unlocked) return done;
    return '$current/$target';
  }

  // ---- Courses ----
  String get searchCourses =>
      isId ? 'Cari materi... (misal: HTML, variabel)' : 'Search courses... (e.g. HTML, variables)';
  String get noCoursesInTrack =>
      isId ? 'Belum ada course di track ini.' : 'No courses in this track yet.';
  String get noCourseMatch =>
      isId ? 'Tidak ada course yang cocok.' : 'No matching courses.';
  String get courseLocked => isId
      ? 'Selesaikan course sebelumnya untuk membuka ini.'
      : 'Complete the previous course to unlock this one.';
  String get searchLessons =>
      isId ? 'Cari lesson di course ini...' : 'Search lessons in this course...';
  String get noLessonMatch =>
      isId ? 'Tidak ada lesson yang cocok.' : 'No matching lessons.';
  String exercisesCount(int n) {
    if (isId) return '$n soal';
    return n == 1 ? '1 exercise' : '$n exercises';
  }

  // ---- Onboarding ----
  String get onboardingSkip => isId ? 'Lewati' : 'Skip';
  String get onboardingNext => isId ? 'Lanjut' : 'Next';
  String get onboardingGetStarted => isId ? 'Mulai belajar' : 'Get started';
  String get onboardingTrackTitle =>
      isId ? 'Pilih track belajar' : 'Pick a learning track';
  String get onboardingTrackBody => isId
      ? 'Track mengelompokkan course (Web, Mobile, dll). Tap track untuk melihat daftar course di dalamnya.'
      : 'Tracks group related courses (Web, Mobile, etc.). Tap a track to see its courses.';
  String get onboardingUnlockTitle =>
      isId ? 'Course terbuka berurutan' : 'Courses unlock in order';
  String get onboardingUnlockBody => isId
      ? 'Course berikutnya terkunci sampai course sebelumnya 100% selesai. Selesaikan lesson dan exercise untuk membuka yang berikutnya.'
      : 'The next course stays locked until the previous one is 100% complete. Finish lessons and exercises to unlock more.';
  String get onboardingStreakTitle =>
      isId ? 'Jaga streak harian' : 'Keep your daily streak';
  String get onboardingStreakBody => isId
      ? 'Setiap hari kamu belajar (meski jawaban salah), streak bertambah. Rajin belajar = streak lebih panjang!'
      : 'Every day you study (even if answers are wrong), your streak grows. Show up daily to build it!';
  String get onboardingSyncTitle =>
      isId ? 'Progress tersinkron' : 'Progress syncs everywhere';
  String get onboardingSyncBody => isId
      ? 'Progress disimpan di cloud — lanjutkan di website atau app ini kapan saja. Ganti bahasa di Profil kapan pun.'
      : 'Progress is saved in the cloud — continue on the website or this app anytime. Switch language in Profile.';

  // ---- How it works card ----
  String get howItWorksTitle => isId ? 'Cara pakai' : 'How it works';
  String get howItWorksTip1 => isId
      ? 'Baca lesson, lalu kerjakan exercise di akhir lesson.'
      : 'Read the lesson, then complete exercises at the end.';
  String get howItWorksTip2 => isId
      ? 'Course berikutnya terkunci sampai course sebelumnya 100%.'
      : 'The next course unlocks after the previous one hits 100%.';
  String get howItWorksTip3 => isId
      ? 'Belajar tiap hari untuk mempertahankan streak.'
      : 'Study every day to keep your streak going.';
  String get howItWorksReplay =>
      isId ? 'Lihat panduan lagi' : 'View guide again';
  String get dismiss => isId ? 'Tutup' : 'Dismiss';

  // ---- Offline ----
  String get offlineBannerMessage => isId
      ? 'Offline — menampilkan konten yang pernah dibuka. Progress akan tersimpan saat online.'
      : 'Offline — showing cached content. Progress will sync when you are back online.';

  String get loadError => isId
      ? 'Gagal memuat. Periksa koneksi internet.'
      : 'Could not load. Check your internet connection.';
  String get retry => isId ? 'Coba lagi' : 'Retry';
  String get offlineWriteFailed => isId
      ? 'Tidak bisa menyimpan — kamu sedang offline. Coba lagi saat online.'
      : 'Could not save — you are offline. Try again when back online.';
  String get offlineSubmitDisabled => isId
      ? 'Kamu offline — sambungkan internet untuk mengerjakan exercise dan menyimpan progress.'
      : 'You are offline — connect to the internet to answer exercises and save progress.';
  String get videoLessonOpen => isId ? 'Buka video' : 'Open video';
  String get videoOpenFailed => isId
      ? 'Tidak bisa membuka link video.'
      : 'Could not open the video link.';

  // ---- Lesson / exercise ----
  String get startExercises => isId ? 'Mulai exercise' : 'Start exercises';
  String exerciseOf(int current, int total) =>
      isId ? 'Exercise $current dari $total' : 'Exercise $current of $total';
  String get checkAnswer => isId ? 'Periksa jawaban' : 'Check answer';
  String get typeYourAnswer => isId ? 'Ketik jawabanmu' : 'Type your answer';
  String correctAnswerHint(String answer) =>
      isId ? 'Jawaban benar: $answer' : 'Correct answer: $answer';
  String get correct => isId ? 'Benar!' : 'Correct!';
  String get notQuite => isId ? 'Belum tepat.' : 'Not quite.';
  String get explanation => isId ? 'Penjelasan' : 'Explanation';
  String get nextExercise => isId ? 'Exercise berikutnya' : 'Next exercise';
  String get finish => isId ? 'Selesai' : 'Finish';

  // ---- Exercise complete ----
  String get exerciseComplete => isId ? 'Exercise Selesai!' : 'Exercise Complete!';
  String get backToLesson => isId ? 'Kembali ke Lesson' : 'Back to Lesson';
  String get progressSaved => isId
      ? 'Progress tersimpan dan tersinkron ke website.'
      : 'Progress saved and synced to the website.';
  String get points => isId ? 'Poin' : 'Points';
  String get correctLabel => isId ? 'Benar' : 'Correct';
  String completeMessage(double accuracy) {
    if (accuracy >= 1.0) return isId ? 'Sempurna! 🎉' : 'Perfect! 🎉';
    if (accuracy >= 0.8) return isId ? 'Luar biasa!' : 'Excellent!';
    if (accuracy >= 0.5) return isId ? 'Bagus, terus latihan!' : 'Good job, keep practicing!';
    return isId ? 'Jangan menyerah — coba lagi!' : "Don't give up — try again!";
  }
}
