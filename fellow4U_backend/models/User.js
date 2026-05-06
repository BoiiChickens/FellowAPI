const mongoose = require('mongoose');

const UserSchema = new mongoose.Schema({
  firstName: { type: String, required: true },
  lastName: { type: String, required: true },
  password: { type: String, required: true },
  avatarUrl: { type: String, default: 'https://images.pexels.com/photos/415829/pexels-photo-415829.jpeg' }
});

module.exports = mongoose.model('User', UserSchema);