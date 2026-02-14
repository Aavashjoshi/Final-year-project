import nodemailer from "nodemailer";

export async function sendOtpEmail(toEmail, otp) {
  const transporter = nodemailer.createTransport({
    service: "gmail",
    auth: {
      user: process.env.EMAIL_USER,
      pass: process.env.EMAIL_APP_PASS,
    },
  });

  await transporter.sendMail({
    from: `"NeoHouse IoT" <${process.env.EMAIL_USER}>`,
    to: toEmail,
    subject: "NeoHouse OTP Verification Code",
    text: `Your OTP is: ${otp}\n\nThis code will expire in 2 minutes.`,
  });
}
