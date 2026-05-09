const mongoose = require('mongoose');

// ✅ User model — password sẽ được hash bằng bcrypt ở server.js trước khi lưu
const UserSchema = new mongoose.Schema(
  {
    firstName: { type: String, required: true, trim: true },
    lastName: { type: String, required: true, trim: true },
    // ✅ password lưu dạng bcrypt hash (xử lý ở server.js)
    password: { type: String, required: true },
    avatarUrl: {
      type: String,
      // ✅ FIX: Dùng ảnh từ Pexels thay vì via.placeholder.com (không ổn định)
      default:
        'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg',
    },
  },
  {
    timestamps: true, // ✅ Thêm createdAt & updatedAt
  }
);

module.exports = mongoose.model('User', UserSchema);