class SubjectData {
  static const Map<String, Map<String, dynamic>> data = {
    'Matematika': {
      'topic': 'Aljabar, Logika, dan Geometri',
      'content': '''
Matematika adalah ratu dari ilmu pengetahuan. Dalam sesi ini, kita akan mengeksplorasi tiga pilar utama:
1. **Aljabar**: Manipulasi simbol matematika dan aturan untuk memanipulasi simbol tersebut.
2. **Logika**: Dasar dari pembuktian matematika dan pemrograman.
3. **Geometri**: Studi tentang titik, garis, bidang, dan ruang.
''',
      'quiz': [
        {
          'question': 'Jika 2x + 5 = 15, berapakah nilai x?',
          'options': ['5', '10', '7.5', '20'],
          'answer_index': 0,
          'xp_reward': 20,
        },
        {
          'question': 'Berapakah jumlah sudut dalam sebuah segitiga?',
          'options': ['90°', '180°', '270°', '360°'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Manakah yang merupakan bilangan prima?',
          'options': ['4', '9', '15', '17'],
          'answer_index': 3,
          'xp_reward': 20,
        },
        {
          'question': 'Hasil dari 5! (5 faktorial) adalah...',
          'options': ['120', '60', '24', '150'],
          'answer_index': 0,
          'xp_reward': 20,
        },
        {
          'question': 'Luas lingkaran dengan jari-jari r adalah...',
          'options': ['2πr', 'πr^2', '2πr^2', 'πd'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Jika p → q benar dan p benar, maka q harus...',
          'options': ['Salah', 'Benar', 'Mungkin', 'Tidak dapat ditentukan'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Volume kubus dengan sisi 3 cm adalah...',
          'options': ['9 cm³', '18 cm³', '27 cm³', '36 cm³'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Akar kuadrat dari 144 adalah...',
          'options': ['10', '11', '12', '14'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Persamaan garis lurus y = mx + c. Apa itu m?',
          'options': [
            'Titik potong y',
            'Gradien/Kemiringan',
            'Variabel bebas',
            'Konstanta',
          ],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Teorema Pythagoras berlaku pada segitiga...',
          'options': ['Sama sisi', 'Sama kaki', 'Siku-siku', 'Sembarang'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Himpunan kosong dilambangkan dengan...',
          'options': ['{0}', '∅', '∞', '∑'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Nilai dari sin 90° adalah...',
          'options': ['0', '0.5', '1', '∞'],
          'answer_index': 2,
          'xp_reward': 20,
        },
      ],
    },
    'Fisika': {
      'topic': 'Gaya, Gerak, dan Energi',
      'content': '''
Fisika mempelajari bagaimana alam semesta bekerja pada tingkat paling fundamental.
1. **Gaya**: Dorongan atau tarikan yang menyebabkan benda bergerak.
2. **Gerak**: Perubahan posisi benda terhadap waktu.
3. **Energi**: Kemampuan untuk melakukan usaha.
''',
      'quiz': [
        {
          'question': 'Satuan internasional untuk gaya adalah...',
          'options': ['Joule', 'Watt', 'Newton', 'Pascal'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Hukum I Newton sering disebut hukum...',
          'options': [
            'Aksi-Reaksi',
            'Kekekalan Energi',
            'Inersia (Kelembaman)',
            'Gravitasi',
          ],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Energi potensial bergantung pada...',
          'options': ['Kecepatan', 'Massa dan Ketinggian', 'Waktu', 'Suhu'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Berapakah kecepatan gravitasi rata-rata di Bumi?',
          'options': ['8.8 m/s²', '9.8 m/s²', '10.8 m/s²', '1.6 m/s²'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Alat untuk mengukur arus listrik adalah...',
          'options': ['Voltmeter', 'Ohmmeter', 'Amperemeter', 'Barometer'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Perubahan wujud dari gas ke cair disebut...',
          'options': ['Mencair', 'Menyublim', 'Mengembun', 'Membeku'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Cahaya merambat paling cepat di...',
          'options': ['Air', 'Udara', 'Kaca', 'Ruang hampa'],
          'answer_index': 3,
          'xp_reward': 20,
        },
        {
          'question':
              'Gaya yang menahan benda tetap di permukaan tanah disebut...',
          'options': [
            'Gaya Gesek',
            'Gaya Magnet',
            'Gaya Gravitasi',
            'Gaya Pegas',
          ],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Rumus usaha (W) adalah...',
          'options': ['m . a', 'F . s', 'P . t', 'V / I'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Prinsip kerja kapal selam menggunakan hukum...',
          'options': ['Pascal', 'Archimedes', 'Bernoulli', 'Newton'],
          'answer_index': 1,
          'xp_reward': 20,
        },
      ],
    },
    'Kimia': {
      'topic': 'Tabel Periodik dan Reaksi Dasar',
      'content': '''
Kimia adalah studi tentang materi dan perubahannya.
1. **Tabel Periodik**: Susunan unsur-unsur kimia.
2. **Reaksi Kimia**: Proses di mana zat berubah menjadi zat baru.
''',
      'quiz': [
        {
          'question': 'Lambang unsur untuk Emas adalah...',
          'options': ['Ag', 'Fe', 'Au', 'Cu'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Zat yang memiliki pH di bawah 7 disebut...',
          'options': ['Basa', 'Garam', 'Asam', 'Netral'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Gas yang paling banyak di atmosfer Bumi adalah...',
          'options': ['Oksigen', 'Nitrogen', 'Karbon Dioksida', 'Argon'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Rumus kimia untuk air adalah...',
          'options': ['CO2', 'H2O', 'NaCl', 'O2'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Bagian atom yang bermuatan positif adalah...',
          'options': ['Elektron', 'Neutron', 'Proton', 'Inti'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question':
              'Ikatan yang terjadi karena penggunaan bersama pasangan elektron disebut...',
          'options': [
            'Ikatan Ion',
            'Ikatan Logam',
            'Ikatan Kovalen',
            'Ikatan Hidrogen',
          ],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Siapa penemu Tabel Periodik?',
          'options': ['Einstein', 'Mendeleev', 'Newton', 'Curie'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'NaCl adalah nama kimia untuk...',
          'options': ['Gula', 'Cuka', 'Garam dapur', 'Baking soda'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Proses pembakaran membutuhkan gas...',
          'options': ['Hidrogen', 'Helium', 'Oksigen', 'Nitrogen'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Unsur terkecil dalam tabel periodik adalah...',
          'options': ['Helium', 'Hidrogen', 'Litium', 'Karbon'],
          'answer_index': 1,
          'xp_reward': 20,
        },
      ],
    },
    'English': {
      'topic': 'Grammar and Vocabulary',
      'content': '''
Mastering English requires balancing grammar rules and vocabulary expansion.
1. **Grammar**: The structure of the language.
2. **Vocabulary**: The words needed to express ideas.
''',
      'quiz': [
        {
          'question': 'What is the past tense of "Go"?',
          'options': ['Gone', 'Goes', 'Went', 'Going'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Choose the correct preposition: "I am __ the airport."',
          'options': ['in', 'at', 'on', 'under'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'What is the synonym of "Happy"?',
          'options': ['Sad', 'Angry', 'Joyful', 'Tired'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Which one is an adjective?',
          'options': ['Run', 'Beautiful', 'Slowly', 'Elephant'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'She ___ a student.',
          'options': ['am', 'are', 'is', 'be'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Antonym of "Strong" is...',
          'options': ['Powerful', 'Weak', 'Mighty', 'Hard'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': '"Break a leg" means...',
          'options': ['Have an accident', 'Good luck', 'Go home', 'Scream'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'A person who cooks is a...',
          'options': ['Cooker', 'Chef', 'Cooking', 'Kitchener'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Present continuous of "Sing" is...',
          'options': ['Song', 'Sang', 'Singing', 'Sings'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Which word is plural?',
          'options': ['Child', 'Tooth', 'Feet', 'Mouse'],
          'answer_index': 2,
          'xp_reward': 20,
        },
      ],
    },
    'Sejarah': {
      'topic': 'Sejarah Dunia dan Indonesia',
      'content': '''
Mempelajari sejarah membantu kita memahami masa lalu untuk membangun masa depan.
1. **Sejarah Indonesia**: Dari kerajaan hingga kemerdekaan.
2. **Sejarah Dunia**: Peristiwa besar yang mengubah peradaban.
''',
      'quiz': [
        {
          'question': 'Kapan Indonesia memproklamasikan kemerdekaan?',
          'options': [
            '17 Agustus 1944',
            '17 Agustus 1945',
            '18 Agustus 1945',
            '1 Juni 1945',
          ],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Siapa yang membacakan teks proklamasi?',
          'options': [
            'Moh. Hatta',
            'Soeharto',
            'Ir. Soekarno',
            'Sutan Sjahrir',
          ],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Candi Borobudur dibangun oleh dinasti...',
          'options': ['Sanjaya', 'Syailendra', 'Majapahit', 'Singasari'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Perang Dunia I pecah pada tahun...',
          'options': ['1914', '1918', '1939', '1945'],
          'answer_index': 0,
          'xp_reward': 20,
        },
        {
          'question': 'Penemu benua Amerika adalah...',
          'options': [
            'Vasco da Gama',
            'Christopher Columbus',
            'Magellan',
            'Marco Polo',
          ],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Kerajaan Islam pertama di Indonesia adalah...',
          'options': ['Demak', 'Samudera Pasai', 'Aceh', 'Banten'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question': 'Sumpah Pemuda dicetuskan pada tanggal...',
          'options': [
            '28 Oktober 1928',
            '20 Mei 1908',
            '10 November 1945',
            '17 Agustus 1945',
          ],
          'answer_index': 0,
          'xp_reward': 20,
        },
        {
          'question': 'Mata uang pertama Indonesia adalah...',
          'options': ['Rupiah', 'Gulden', 'ORI', 'Dolar'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Revolusi Industri dimulai di negara...',
          'options': ['Prancis', 'Jerman', 'Inggris', 'Amerika Serikat'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': 'Siapa pengetik teks proklamasi Indonesia?',
          'options': ['Sayuti Melik', 'Sukarni', 'Fatmawati', 'Wikana'],
          'answer_index': 0,
          'xp_reward': 20,
        },
      ],
    },
    'Japan': {
      'topic': 'Bahasa dan Budaya',
      'content': '''
Belajar Bahasa Jepang mencakup tata bahasa, huruf (Hiragana, Katakana, Kanji), dan etika.
''',
      'quiz': [
        {
          'question': 'Apa bahasa Jepangnya "Terima Kasih"?',
          'options': ['Konnichiwa', 'Arigatou', 'Sayounara', 'Sumimasen'],
          'answer_index': 1,
          'xp_reward': 20,
        },
        {
          'question':
              'Huruf Jepang yang digunakan untuk kata serapan asing adalah...',
          'options': ['Hiragana', 'Kanji', 'Katakana', 'Romaji'],
          'answer_index': 2,
          'xp_reward': 20,
        },
        {
          'question': '"Ohayou" digunakan untuk menyapa di...',
          'options': ['Siang hari', 'Malam hari', 'Pagi hari', 'Sore hari'],
          'answer_index': 2,
          'xp_reward': 20,
        },
      ],
    },
  };
}
