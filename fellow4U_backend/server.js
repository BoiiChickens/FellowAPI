const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const bcrypt = require('bcryptjs'); // ✅ FIX: Hash password, cần chạy: npm install bcryptjs
const User = require('./models/User');
const Trip = require('./models/Trip');
const Photo = require('./models/Photo');

const app = express();

// ✅ FIX: CORS cho phép Flutter Web (localhost) và Android emulator (10.0.2.2) gọi được
app.use(cors({
  origin: '*', // Cho phép mọi origin trong môi trường dev
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(express.json());

// ─── UPLOAD CONFIG ────────────────────────────────────────────────────────────

const uploadDir = 'uploads';
if (!fs.existsSync(uploadDir)) {
  fs.mkdirSync(uploadDir);
}
app.use('/uploads', express.static(uploadDir));

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  // ✅ Giữ nguyên tên file an toàn, tránh ký tự đặc biệt
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, `${Date.now()}${ext}`);
  },
});

// ✅ FIX: Chỉ cho phép upload file ảnh, tránh upload file nguy hiểm
const upload = multer({
  storage,
  limits: { fileSize: 5 * 1024 * 1024 }, // Giới hạn 5MB
  fileFilter: (req, file, cb) => {
    const allowed = /jpeg|jpg|png|gif|webp/;
    const ext = allowed.test(path.extname(file.originalname).toLowerCase());
    const mime = allowed.test(file.mimetype);
    if (ext && mime) return cb(null, true);
    cb(new Error('Chỉ cho phép upload file ảnh (jpg, png, gif, webp)'));
  },
});

// ─── MONGODB ATLAS ─────────────────────────────────────────────────────────────

mongoose
  .connect(
    'mongodb+srv://thang107949_db_user:lwm4HCTuAE66jVuI@cluster0.p6mqzhv.mongodb.net/test?appName=Cluster0'
  )
  .then(() => console.log('✅ Connected to MongoDB Atlas'))
  .catch((err) => console.error('❌ Connection error:', err));

// ─── HELPER ───────────────────────────────────────────────────────────────────

// ✅ FIX: Tạo URL ảnh động dựa theo host thực tế, không hardcode localhost
function getUploadUrl(req, filename) {
  const protocol = req.protocol; // http hoặc https
  const host = req.get('host'); // localhost:3000 hoặc IP thực
  return `${protocol}://${host}/uploads/${filename}`;
}

// ─── USER APIs ────────────────────────────────────────────────────────────────

// GET user theo ID
app.get('/api/user/:id', async (req, res) => {
  try {
    // ✅ FIX: Loại bỏ password khỏi response, không trả về cho client
    const user = await User.findById(req.params.id).select('-password');
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }
    res.json(user);
  } catch (err) {
    // ✅ FIX: Phân biệt lỗi ID không hợp lệ vs lỗi server
    if (err.kind === 'ObjectId') {
      return res.status(400).json({ message: 'Invalid user ID format' });
    }
    res.status(500).json({ error: err.message });
  }
});

// PUT cập nhật profile
app.put('/api/user/update', async (req, res) => {
  try {
    const { userId, firstName, lastName } = req.body;
    if (!userId || !firstName || !lastName) {
      return res.status(400).json({ message: 'userId, firstName và lastName là bắt buộc' });
    }
    const updatedUser = await User.findByIdAndUpdate(
      userId,
      { firstName: firstName.trim(), lastName: lastName.trim() },
      { new: true }
    ).select('-password');
    if (!updatedUser) return res.status(404).json({ message: 'User not found' });
    res.json(updatedUser);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// ✅ Cập nhật avatarUrl — dùng khi user chọn ảnh từ thư viện làm avatar
app.put('/api/user/update-avatar', async (req, res) => {
  try {
    const { userId, avatarUrl } = req.body;
    if (!userId || !avatarUrl) {
      return res.status(400).json({ message: 'userId và avatarUrl là bắt buộc' });
    }
    const updatedUser = await User.findByIdAndUpdate(
      userId,
      { avatarUrl },
      { new: true }
    ).select('-password');
    if (!updatedUser) return res.status(404).json({ message: 'User not found' });
    res.json(updatedUser);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// ✅ FIX: Thêm route change-password — trước đây KHÔNG TỒN TẠI trên server
// Flutter gọi PUT /api/user/change-password nhưng backend không có → luôn lỗi
app.put('/api/user/change-password', async (req, res) => {
  try {
    const { userId, currentPassword, newPassword } = req.body;

    if (!userId || !currentPassword || !newPassword) {
      return res.status(400).json({ message: 'Thiếu thông tin bắt buộc' });
    }

    if (newPassword.length < 6) {
      return res.status(400).json({ message: 'Mật khẩu mới phải có ít nhất 6 ký tự' });
    }

    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }

    // ✅ So sánh password: hỗ trợ cả bcrypt hash lẫn plaintext (migration friendly)
    let isMatch = false;
    const looksHashed = user.password.startsWith('$2');
    if (looksHashed) {
      isMatch = await bcrypt.compare(currentPassword, user.password);
    } else {
      // Plaintext comparison (dành cho data cũ chưa hash)
      isMatch = user.password === currentPassword;
    }

    if (!isMatch) {
      return res.status(401).json({ message: 'Mật khẩu hiện tại không đúng' });
    }

    // ✅ Hash mật khẩu mới trước khi lưu
    const hashedNew = await bcrypt.hash(newPassword, 10);
    user.password = hashedNew;
    await user.save();

    res.json({ message: '✅ Đổi mật khẩu thành công' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─── TRIP APIs ────────────────────────────────────────────────────────────────

// POST tạo trip mới
app.post('/api/trips', async (req, res) => {
  try {
    // ✅ FIX: Validate location bắt buộc
    if (!req.body.location) {
      return res.status(400).json({ message: 'location là bắt buộc' });
    }
    const newTrip = new Trip(req.body);
    await newTrip.save();
    res.status(201).json(newTrip);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// GET tất cả trips
// ✅ FIX: Thêm sort để trip mới nhất luôn ở cuối (Flutter lấy .last)
app.get('/api/trips', async (req, res) => {
  try {
    const trips = await Trip.find().sort({ _id: 1 }); // Cũ → mới
    res.json(trips);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─── PHOTO APIs ───────────────────────────────────────────────────────────────

// POST lưu ảnh qua URL có sẵn
app.post('/api/photos', async (req, res) => {
  try {
    const { url, userId } = req.body;
    if (!url) return res.status(400).json({ message: 'url là bắt buộc' });

    const newPhoto = new Photo({ url, userId });
    await newPhoto.save();
    res.status(201).json(newPhoto);
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

// POST upload file ảnh thực tế (Multipart)
app.post('/api/photos/upload', upload.single('image'), async (req, res) => {
  try {
    const { userId } = req.body;
    if (!req.file) return res.status(400).json({ message: 'Không có file được upload' });

    // ✅ FIX: URL động thay vì hardcode localhost:3000
    // Khi Flutter Web gọi từ Chrome → host = localhost:3000
    // Khi gọi từ Android emulator → host = 10.0.2.2:3000
    const imageUrl = getUploadUrl(req, req.file.filename);

    const newPhoto = new Photo({ url: imageUrl, userId });
    await newPhoto.save();
    res.status(201).json(newPhoto);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// GET tất cả photos — sort mới nhất lên đầu
app.get('/api/photos', async (req, res) => {
  try {
    const photos = await Photo.find().sort({ createdAt: -1 });
    res.json(photos);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// DELETE ảnh theo ID — xóa cả file vật lý trên disk
app.delete('/api/photos/:id', async (req, res) => {
  try {
    const photo = await Photo.findById(req.params.id);
    if (!photo) return res.status(404).json({ message: 'Photo not found' });

    // Xóa file vật lý nếu là file local (không xóa nếu là URL ngoài)
    if (photo.url && photo.url.includes('/uploads/')) {
      const filename = photo.url.split('/uploads/')[1];
      const filePath = path.join(uploadDir, filename);
      if (fs.existsSync(filePath)) {
        fs.unlinkSync(filePath);
      }
    }

    await Photo.findByIdAndDelete(req.params.id);
    res.json({ message: '✅ Đã xóa ảnh thành công' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ─── MULTER ERROR HANDLER ─────────────────────────────────────────────────────
// ✅ Bắt lỗi từ multer (file quá lớn, sai định dạng) trả về message rõ ràng
app.use((err, req, res, next) => {
  if (err instanceof multer.MulterError || err.message) {
    return res.status(400).json({ error: err.message });
  }
  next(err);
});

// ─── START SERVER ─────────────────────────────────────────────────────────────

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`🚀 Server running on http://localhost:${PORT}`);
});