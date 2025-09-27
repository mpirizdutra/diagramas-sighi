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
