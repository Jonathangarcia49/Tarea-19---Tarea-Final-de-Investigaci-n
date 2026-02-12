const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');
const path = require('path');
require('dotenv').config();

const authRoutes = require('./routes/auth');
const bookRoutes = require('./routes/books');
const studentRoutes = require('./routes/students');
const errorHandler = require('./middleware/errorHandler');

const app = express();
const PORT = process.env.PORT || 3000;

// Seguridad
app.use(helmet());

// CORS
app.use(cors({
    origin: '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE'],
    allowedHeaders: ['Content-Type', 'Authorization']
}));

// Rate limit
const limiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 100,
    message: 'Demasiadas peticiones desde esta IP, intenta nuevamente en 15 minutos'
});

app.use('/api/', limiter);

// Body parser
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Logger
app.use(morgan('combined'));

// Archivos estáticos
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Rutas
app.use('/api/auth', authRoutes);
app.use('/api/books', bookRoutes);
app.use('/api/students', studentRoutes);

// Health check
app.get('/health', (req, res) => {
    res.json({
        success: true,
        message: 'API funcionando correctamente',
        timestamp: new Date().toISOString(),
        uptime: process.uptime()
    });
});

// Ruta raíz
app.get('/', (req, res) => {
    res.json({
        success: true,
        message: 'API REST - Sistema de Gestión de Libros y Estudiantes',
        version: '1.0.0',
        endpoints: {
            auth: {
                login: 'POST /api/auth/login',
                register: 'POST /api/auth/register',
                verify: 'GET /api/auth/verify'
            },
            books: {
                getAll: 'GET /api/books',
                getById: 'GET /api/books/:id',
                create: 'POST /api/books',
                update: 'PUT /api/books/:id',
                delete: 'DELETE /api/books/:id'
            },
            students: {
                getAll: 'GET /api/students',
                getById: 'GET /api/students/:id',
                create: 'POST /api/students',
                update: 'PUT /api/students/:id',
                delete: 'DELETE /api/students/:id'
            }
        }
    });
});

// 404
app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: 'Ruta no encontrada'
    });
});

// Manejador de errores
app.use(errorHandler);

// Servidor
app.listen(PORT, '0.0.0.0', () => {
    console.log('Servidor iniciado exitosamente');
    console.log(`Puerto: ${PORT}`);
    console.log(`Ambiente: ${process.env.NODE_ENV || 'development'}`);
    console.log(`Timestamp: ${new Date().toLocaleString()}`);
    console.log('Endpoints disponibles:');
    console.log(`- http://localhost:${PORT}/`);
    console.log(`- http://localhost:${PORT}/api/auth`);
    console.log(`- http://localhost:${PORT}/api/books`);
    console.log(`- http://localhost:${PORT}/api/students`);
});

// Errores no capturados
process.on('unhandledRejection', (err) => {
    console.error('Unhandled Promise Rejection:', err);
    process.exit(1);
});

process.on('uncaughtException', (err) => {
    console.error('Uncaught Exception:', err);
    process.exit(1);
});

module.exports = app;
