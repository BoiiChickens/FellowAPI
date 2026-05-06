const mongoose = require('mongoose');

const TripSchema = new mongoose.Schema({
  location: { type: String, required: true },
  date: String,
  fromTime: String,
  toTime: String,
  fee: String,
  travelers: Number
});

module.exports = mongoose.model('Trip', TripSchema);