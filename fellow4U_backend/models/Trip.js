const mongoose = require('mongoose');

// ✅ FIX: Thêm userId để mỗi trip thuộc về 1 user cụ thể
// Trước đây Trip không có userId → mọi user thấy trip của nhau
// Flutter lấy trips.last → có thể lấy nhầm trip của người khác
const TripSchema = new mongoose.Schema(
  {
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      // ✅ Không required để không breaking change với data cũ
    },
    location: { type: String, required: true },
    date: { type: String, default: '' },
    fromTime: { type: String, default: '00:00' },
    toTime: { type: String, default: '00:00' },
    fee: { type: String, default: '0' },
    travelers: { type: Number, default: 1 },
  },
  {
    timestamps: true, // ✅ Thêm createdAt & updatedAt tự động
  }
);

module.exports = mongoose.model('Trip', TripSchema);