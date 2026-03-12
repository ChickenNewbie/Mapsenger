import express from 'express';
import cors from 'cors';
import http from 'http';
import { Server } from 'socket.io';
import dotenv from 'dotenv';

// Import file route (Tạm thời // comment lại nếu bạn chưa tạo file authRoutes.js nhé)
import authRouter from './routes/authRoutes.js'; 

dotenv.config();

const app = express();
const server = http.createServer(app);

const io = new Server(server, {
    cors: {
        origin: "*",
        methods: ["GET", "POST"]
    }
});

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
    res.send('Server Mapsenger đang chạy ngon lành!');
});
app.use('/api', authRouter); 

app.use((req, res, next) => {
  res.status(404).json({ message: 'Endpoint not found' });
});

io.on('connection', (socket) => {
    console.log(`🔌 Một user vừa kết nối: ${socket.id}`);

    socket.on('disconnect', () => {
        console.log(`❌ User ngắt kết nối: ${socket.id}`);
    });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
    console.log(`🚀 Server đang chạy tại http://localhost:${PORT}`);
});