import express from 'express';
import routes from './routes/index.js';

const app = express();

app.use(express.json());
app.use('/api', routes);

app.use((req, res) => res.status(404).json({ error: 'Recurso no encontrado' }));

// Manejador central de errores (Express lo reconoce por sus 4 parámetros)
app.use((error, req, res, next) => {
  const status = error.status || 500;
  if (status >= 500) console.error(error);
  res.status(status).json({ error: status >= 500 ? 'Error interno del servidor' : 'Solicitud no válida' });
});

export default app;
