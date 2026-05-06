const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const User = require('./models/User');
const Trip = require('./models/Trip'); // Đảm bảo đã import đúng file Trip mới sửa

const app = express();
app.use(cors());
app.use(express.json());

// Kết nối MongoDB
mongoose.connect('mongodb+srv://thang107949_db_user:lwm4HCTuAE66jVuI@cluster0.p6mqzhv.mongodb.net/?appName=Cluster0')
  .then(() => console.log('Connected to MongoDB'))
  .catch(err => console.error('Connection error:', err));

// --- API USER ---
app.put('/api/user/update', async (req, res) => {
    try {
        const { userId, firstName, lastName } = req.body;
        const updatedUser = await User.findByIdAndUpdate(userId, { firstName, lastName }, { new: true });
        res.json(updatedUser);
    } catch (err) { res.status(400).json({ error: err.message }); }
});

app.put('/api/user/change-password', async (req, res) => {
    try {
        const { userId, currentPassword, newPassword } = req.body;
        const user = await User.findById(userId);
        if (!user || user.password !== currentPassword) return res.status(400).json({ message: "Mật khẩu cũ không đúng" });
        user.password = newPassword;
        await user.save();
        res.json({ message: "Đổi mật khẩu thành công" });
    } catch (err) { res.status(500).json({ error: err.message }); }
});

// --- API TRIPS (BỔ SUNG CHO NÚT DONE) ---
app.post('/api/trips', async (req, res) => {
    try {
        // req.body sẽ chứa toàn bộ Map dữ liệu từ Flutter gửi qua
        const newTrip = new Trip(req.body);
        await newTrip.save();
        res.status(201).json(newTrip);
    } catch (err) {
        res.status(400).json({ error: err.message });
    }
});

// API Lấy danh sách Trip (để hiển thị lên màn hình Next Trip nếu cần)
app.get('/api/trips', async (req, res) => {
    try {
        const trips = await Trip.find().sort({ createdAt: -1 });
        res.json(trips);
    } catch (err) { res.status(500).json({ error: err.message }); }
});

const PORT = 3000;
app.listen(PORT, () => console.log(`Server đang chạy tại: http://localhost:${PORT}`));