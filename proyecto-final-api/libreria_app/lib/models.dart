class User {
  final int id;
  final String username;
  final String email;
  final String role;

  User(
      {required this.id,
      required this.username,
      required this.email,
      required this.role});

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        username: json['username'],
        email: json['email'],
        role: json['role'],
      );
}

class Book {
  final int? id;
  final String title;
  final String author;
  final String? isbn;
  final int? year;
  final String? genre;
  final String? description;
  final String? imageUrl;
  final bool available;

  Book({
    this.id,
    required this.title,
    required this.author,
    this.isbn,
    this.year,
    this.genre,
    this.description,
    this.imageUrl,
    this.available = true,
  });

  factory Book.fromJson(Map<String, dynamic> json) => Book(
        id: json['id'],
        title: json['title'],
        author: json['author'],
        isbn: json['isbn'],
        year: json['year'],
        genre: json['genre'],
        description: json['description'],
        imageUrl: json['image_url'],
        available: json['available'] == 1 || json['available'] == true,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'author': author,
        if (isbn != null) 'isbn': isbn,
        if (year != null) 'year': year,
        if (genre != null) 'genre': genre,
        if (description != null) 'description': description,
        'available': available,
      };
}

class Student {
  final int? id;
  final String firstName;
  final String lastName;
  final String email;
  final String studentCode;
  final String? phone;
  final String? career;
  final int? semester;
  final String? imageUrl;
  final bool active;

  Student({
    this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.studentCode,
    this.phone,
    this.career,
    this.semester,
    this.imageUrl,
    this.active = true,
  });

  String get fullName => '$firstName $lastName';

  factory Student.fromJson(Map<String, dynamic> json) => Student(
        id: json['id'],
        firstName: json['first_name'],
        lastName: json['last_name'],
        email: json['email'],
        studentCode: json['student_code'],
        phone: json['phone'],
        career: json['career'],
        semester: json['semester'],
        imageUrl: json['image_url'],
        active: json['active'] == 1 || json['active'] == true,
      );

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'student_code': studentCode,
        if (phone != null) 'phone': phone,
        if (career != null) 'career': career,
        if (semester != null) 'semester': semester,
        'active': active,
      };
}
