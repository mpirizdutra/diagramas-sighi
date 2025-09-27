const express = require('express');
const path = require('path');
const bodyParser = require('body-parser');
const session = require('express-session'); // Importamos la librería de sesión

const app = express();
const PORT = 3000;

const USERNAME = 'mpd';
const PASSWORD = 'm@dutra89';

// Configurar el middleware de sesiones
app.use(session({
    secret: 'N!col@s8926.89', // Clave secreta para firmar la cookie de la sesión
    resave: false,
    saveUninitialized: true,
    cookie: { maxAge: 600000 } // Tiempo de vida de la cookie en milisegundos (10 minutos)
}));

app.use(bodyParser.urlencoded({ extended: true }));

// Middleware para servir archivos estáticos (sin autenticación)
app.use(express.static(path.join(__dirname, 'public')));

// Middleware de autenticación (para proteger las rutas)
/* const isAuthenticated = (req, res, next) => {
    // Si el usuario está autenticado en la sesión, permite el acceso
    if (req.session.authenticated) {
        next();
    } else {
        // De lo contrario, redirige al login con un mensaje de error
        res.redirect('/?error=true');
    }
}; */

const isAuthenticated = (req, res, next) => {
    if (req.session.authenticated) {
        next();
    } else {
        // Redirigimos a una página de acceso denegado
        res.status(403).sendFile(path.join(__dirname, 'public', 'acceso-denegado.html'));
    }
};

// Rutas
app.get('/', (req, res) => {
    // Si la sesión del usuario está autenticada, redirige al dashboard.
    if (req.session.authenticated) {
        res.redirect('/dashboard');
    } else {
        // De lo contrario, muestra la página de login.
        res.sendFile(path.join(__dirname, 'public', 'login.html'));
    }
});

app.post('/login', (req, res) => {
    const { username, password } = req.body;

    if (username === USERNAME && password === PASSWORD) {
        // Autenticación exitosa: establece el estado de autenticación en la sesión
        req.session.authenticated = true;
        // Redirige al dashboard
        res.redirect('/dashboard');
    } else {
        // Autenticación fallida: redirige al login con un error
        res.redirect('/?error=true');
    }
});

// Ruta protegida para el dashboard
app.get('/dashboard', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'dashboard.html'));
});
app.get('/organigrama', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'organigrama.html'));
});
app.get('/dashboard_coordinador', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'dashboard_coordinador.html'));
});
app.get('/mapa2', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'mapa2.html'));
});
app.get('/panel-dependecia', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'dashboard_dependecias.html'));
});
app.get('/panel-inventario', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'inventory_manager.html'));
});
app.get('/panel-tecnico', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'dashboard_tecnico.html'));
});

app.get('/panel-solicitante', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'dashboard_solicitante.html'));
});
app.get('/panel-reportes', isAuthenticated, (req, res) => {
    res.sendFile(path.join(__dirname, 'public', 'reportes.html'));
});


// Ruta para cerrar sesión
app.get('/logout', (req, res) => {
    // Destruye la sesión para que el usuario no pueda volver a entrar
    req.session.destroy(err => {
        if (err) {
            return res.redirect('/dashboard');
        }
        res.clearCookie('connect.sid'); // Limpia la cookie de la sesión
        res.redirect('/');
    });
});

app.use((req, res, next) => {
    res.status(404).sendFile(path.join(__dirname, 'public', '404.html'));
});

app.listen(PORT, () => {
    console.log(`Servidor escuchando en http://localhost:${PORT}`);
});