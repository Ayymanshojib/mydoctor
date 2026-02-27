class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String hospital;
  final String location;
  final String city;
  final double rating;
  final int reviewCount;
  final int experience;
  final String avatarEmoji;
  final double consultFee;
  final bool isAvailable;
  final List<String> availableDays;
  final String about;
  final String phone;
  final String email;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.hospital,
    required this.location,
    required this.city,
    required this.rating,
    required this.reviewCount,
    required this.experience,
    required this.avatarEmoji,
    required this.consultFee,
    required this.isAvailable,
    required this.availableDays,
    required this.about,
    this.phone = '',
    this.email = '',
  });

  factory Doctor.fromMap(Map<String, dynamic> data, String id) {
    return Doctor(
      id: id,
      name: data['name'] ?? '',
      specialty: data['specialty'] ?? '',
      hospital: data['hospital'] ?? '',
      location: data['location'] ?? '',
      city: data['city'] ?? '',
      rating: (data['rating'] ?? 4.5).toDouble(),
      reviewCount: (data['reviewCount'] ?? 0).toInt(),
      experience: (data['experience'] ?? 0).toInt(),
      avatarEmoji: data['avatarEmoji'] ?? '👨‍⚕️',
      consultFee: (data['consultFee'] ?? 0).toDouble(),
      isAvailable: data['isAvailable'] ?? true,
      availableDays: List<String>.from(data['availableDays'] ?? []),
      about: data['about'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialty': specialty,
      'hospital': hospital,
      'location': location,
      'city': city,
      'rating': rating,
      'reviewCount': reviewCount,
      'experience': experience,
      'avatarEmoji': avatarEmoji,
      'consultFee': consultFee,
      'isAvailable': isAvailable,
      'availableDays': availableDays,
      'about': about,
      'phone': phone,
      'email': email,
    };
  }
}

const List<String> allSpecialties = [
  'All',
  'Cardiologist',
  'Neurologist',
  'Dermatologist',
  'Orthopedic Surgeon',
  'Pediatrician',
  'Psychiatrist',
  'Gynecologist',
  'Ophthalmologist',
  'Dentist',
  'ENT Specialist',
  'General Physician',
];

const List<String> specialtyList = [
  'Cardiologist',
  'Neurologist',
  'Dermatologist',
  'Orthopedic Surgeon',
  'Pediatrician',
  'Psychiatrist',
  'Gynecologist',
  'Ophthalmologist',
  'Dentist',
  'ENT Specialist',
  'General Physician',
];

const List<String> emojiOptions = ['👨‍⚕️', '👩‍⚕️', '🧑‍⚕️'];

const List<String> allCities = [
  'All Cities',
  'Mumbai',
  'Delhi',
  'Hyderabad',
  'Bangalore',
  'Chennai',
  'Pune',
  'Kolkata',
];
const List<String> cityList = [
  'Mumbai',
  'Delhi',
  'Hyderabad',
  'Bangalore',
  'Chennai',
  'Pune',
  'Kolkata',
];
const List<String> weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

// Seed data to bootstrap Firestore on first run
final List<Map<String, dynamic>> seedDoctors = [
  {
    'name': 'Dr. Aisha Patel',
    'specialty': 'Cardiologist',
    'hospital': 'Apollo Heart Institute',
    'location': 'Bandra West',
    'city': 'Mumbai',
    'rating': 4.9,
    'reviewCount': 312,
    'experience': 14,
    'avatarEmoji': '👩‍⚕️',
    'consultFee': 0.0,
    'isAvailable': true,
    'availableDays': ['Mon', 'Tue', 'Wed', 'Fri'],
    'about':
        'Specialist in interventional cardiology with 14+ years of experience in treating heart diseases and performing complex cardiac procedures.',
    'phone': '+91 9876543210',
    'email': 'aisha.patel@apollo.com',
  },
  {
    'name': 'Dr. Rajiv Sharma',
    'specialty': 'Neurologist',
    'hospital': 'Max Super Speciality Hospital',
    'location': 'Saket',
    'city': 'Delhi',
    'rating': 4.8,
    'reviewCount': 245,
    'experience': 18,
    'avatarEmoji': '🧑‍⚕️',
    'consultFee': 0.0,
    'isAvailable': true,
    'availableDays': ['Mon', 'Wed', 'Thu', 'Sat'],
    'about':
        'Expert neurologist specializing in epilepsy, stroke, and movement disorders with international training from Johns Hopkins.',
    'phone': '+91 9876543211',
    'email': 'rajiv.sharma@max.com',
  },
  {
    'name': 'Dr. Meera Nair',
    'specialty': 'Dermatologist',
    'hospital': 'Fortis Hospital',
    'location': 'Jubilee Hills',
    'city': 'Hyderabad',
    'rating': 4.7,
    'reviewCount': 189,
    'experience': 9,
    'avatarEmoji': '👩‍⚕️',
    'consultFee': 0.0,
    'isAvailable': false,
    'availableDays': ['Tue', 'Thu', 'Sat'],
    'about':
        'Renowned dermatologist offering advanced skin care treatments, laser therapy, and cosmetic dermatology.',
    'phone': '+91 9876543212',
    'email': 'meera.nair@fortis.com',
  },
  {
    'name': 'Dr. Samuel George',
    'specialty': 'Orthopedic Surgeon',
    'hospital': 'Manipal Hospital',
    'location': 'Old Airport Road',
    'city': 'Bangalore',
    'rating': 4.9,
    'reviewCount': 421,
    'experience': 22,
    'avatarEmoji': '🧑‍⚕️',
    'consultFee': 0.0,
    'isAvailable': true,
    'availableDays': ['Mon', 'Tue', 'Thu', 'Fri', 'Sat'],
    'about':
        'Senior orthopedic surgeon specializing in joint replacement, sports medicine, and minimally invasive spine surgery.',
    'phone': '+91 9876543213',
    'email': 'samuel.george@manipal.com',
  },
  {
    'name': 'Dr. Priya Singh',
    'specialty': 'Pediatrician',
    'hospital': "Rainbow Children's Hospital",
    'location': 'Marathahalli',
    'city': 'Bangalore',
    'rating': 4.8,
    'reviewCount': 537,
    'experience': 11,
    'avatarEmoji': '👩‍⚕️',
    'consultFee': 0.0,
    'isAvailable': true,
    'availableDays': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
    'about':
        'Dedicated pediatrician with special interest in child development, vaccinations, and neonatal care.',
    'phone': '+91 9876543214',
    'email': 'priya.singh@rainbow.com',
  },
  {
    'name': 'Dr. Arjun Mehta',
    'specialty': 'Psychiatrist',
    'hospital': 'NIMHANS',
    'location': 'Hosur Road',
    'city': 'Bangalore',
    'rating': 4.6,
    'reviewCount': 203,
    'experience': 13,
    'avatarEmoji': '🧑‍⚕️',
    'consultFee': 0.0,
    'isAvailable': true,
    'availableDays': ['Tue', 'Wed', 'Fri', 'Sat'],
    'about':
        'Certified psychiatrist focusing on anxiety, depression, OCD, and PTSD using evidence-based therapy and medication management.',
    'phone': '+91 9876543215',
    'email': 'arjun.mehta@nimhans.ac.in',
  },
  {
    'name': 'Dr. Fatima Khan',
    'specialty': 'Gynecologist',
    'hospital': 'Cloudnine Hospital',
    'location': 'Malleshwaram',
    'city': 'Bangalore',
    'rating': 4.9,
    'reviewCount': 698,
    'experience': 16,
    'avatarEmoji': '👩‍⚕️',
    'consultFee': 0.0,
    'isAvailable': false,
    'availableDays': ['Mon', 'Wed', 'Fri'],
    'about':
        'Leading gynecologist and obstetrician specializing in high-risk pregnancies, IVF support, and laparoscopic surgeries.',
    'phone': '+91 9876543216',
    'email': 'fatima.khan@cloudnine.com',
  },
  {
    'name': 'Dr. Kiran Reddy',
    'specialty': 'Ophthalmologist',
    'hospital': 'LV Prasad Eye Institute',
    'location': 'Banjara Hills',
    'city': 'Hyderabad',
    'rating': 4.7,
    'reviewCount': 356,
    'experience': 20,
    'avatarEmoji': '🧑‍⚕️',
    'consultFee': 0.0,
    'isAvailable': true,
    'availableDays': ['Mon', 'Tue', 'Thu', 'Sat'],
    'about':
        'Expert ophthalmologist specializing in retinal disorders, LASIK surgery, cataract surgery, and glaucoma management.',
    'phone': '+91 9876543217',
    'email': 'kiran.reddy@lvpei.org',
  },
];
