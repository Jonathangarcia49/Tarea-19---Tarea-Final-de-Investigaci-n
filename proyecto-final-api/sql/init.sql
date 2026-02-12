-- Configurar charset UTF-8
SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- Crear base de datos
CREATE DATABASE IF NOT EXISTS libreria_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE libreria_db;

-- Tabla de usuarios
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role ENUM('admin', 'user') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_username (username),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla de libros
CREATE TABLE IF NOT EXISTS books (
    id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(255) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    year INT,
    genre VARCHAR(100),
    publisher VARCHAR(200),
    pages INT,
    language VARCHAR(50) DEFAULT 'Español',
    description TEXT,
    image_url VARCHAR(500),
    available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_title (title),
    INDEX idx_author (author),
    INDEX idx_isbn (isbn),
    INDEX idx_genre (genre)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Tabla de estudiantes
CREATE TABLE IF NOT EXISTS students (
    id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(20),
    student_code VARCHAR(20) UNIQUE NOT NULL,
    career VARCHAR(150),
    semester INT,
    birth_date DATE,
    address TEXT,
    image_url VARCHAR(500),
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_student_code (student_code),
    INDEX idx_name (first_name, last_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Insertar usuarios (password: admin123)
INSERT INTO users (username, email, password, role) VALUES
('admin', 'admin@libreria.com', '$2b$10$Yligtm07Ir8nN6WrMA1DnuM2ZSM.1PnuU4R3Ucn5RRcEDHb2W1tTG', 'admin'),
('estudiante', 'estudiante@libreria.com', '$2b$10$Yligtm07Ir8nN6WrMA1DnuM2ZSM.1PnuU4R3Ucn5RRcEDHb2W1tTG', 'user');

-- Insertar libros
INSERT INTO books (title, author, isbn, year, genre, publisher, pages, description, available) VALUES
('Cien Años de Soledad', 'Gabriel García Márquez', '978-0307474728', 1967, 'Ficción', 'Editorial Sudamericana', 417, 'Una obra maestra del realismo mágico que narra la historia de la familia Buendía.', TRUE),
('Don Quijote de la Mancha', 'Miguel de Cervantes', '978-8420412146', 1605, 'Clásico', 'Francisco de Robles', 863, 'La novela más importante de la literatura española.', TRUE),
('1984', 'George Orwell', '978-0451524935', 1949, 'Distopía', 'Secker & Warburg', 328, 'Una visión distópica del futuro totalitario.', TRUE),
('El Principito', 'Antoine de Saint-Exupéry', '978-0156012195', 1943, 'Fábula', 'Reynal & Hitchcock', 96, 'Una historia filosófica sobre la amistad y el amor.', TRUE),
('Harry Potter y la Piedra Filosofal', 'J.K. Rowling', '978-0439708180', 1997, 'Fantasía', 'Bloomsbury', 309, 'El inicio de la saga del joven mago.', TRUE);

-- Insertar estudiantes
INSERT INTO students (first_name, last_name, email, phone, student_code, career, semester, birth_date, address, active) VALUES
('Juan', 'Pérez García', 'juan.perez@estudiante.ec', '0987654321', 'EST001', 'Ingeniería en Sistemas', 6, '2002-05-15', 'Esmeraldas, Ecuador', TRUE),
('María', 'González López', 'maria.gonzalez@estudiante.ec', '0987654322', 'EST002', 'Desarrollo de Software', 5, '2003-08-22', 'Esmeraldas, Ecuador', TRUE),
('Carlos', 'Rodríguez Mora', 'carlos.rodriguez@estudiante.ec', '0987654323', 'EST003', 'Ingeniería en Sistemas', 7, '2001-11-30', 'Esmeraldas, Ecuador', TRUE),
('Ana', 'Martínez Silva', 'ana.martinez@estudiante.ec', '0987654324', 'EST004', 'Desarrollo Móvil', 4, '2003-02-18', 'Esmeraldas, Ecuador', TRUE),
('Luis', 'Sánchez Torres', 'luis.sanchez@estudiante.ec', '0987654325', 'EST005', 'Ingeniería en Sistemas', 6, '2002-09-10', 'Esmeraldas, Ecuador', TRUE);
