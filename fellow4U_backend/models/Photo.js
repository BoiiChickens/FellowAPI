const mongoose = require('mongoose');

const PhotoSchema = new mongoose.Schema(
  {
    url: { type: String, required: true },
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
    },
  },
  {

    timestamps: true,
  }
);

module.exports = mongoose.model('Photo', PhotoSchema);