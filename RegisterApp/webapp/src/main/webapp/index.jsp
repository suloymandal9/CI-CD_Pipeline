<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>DevOps Learning | Registration Portal</title>
  <style>
    * { box-sizing: border-box; }
    body { margin: 0; min-height: 100vh; font-family: Arial, Helvetica, sans-serif;
      background: linear-gradient(135deg, #101b35, #174b65); display: flex;
      align-items: center; justify-content: center; padding: 28px; color: #172033; }
    .card { width: 100%; max-width: 560px; background: #fff; border-radius: 18px;
      padding: 34px; box-shadow: 0 18px 50px rgba(0,0,0,.25); }
    .brand { color: #1685a5; font-size: 13px; font-weight: 700; letter-spacing: 1.5px; text-transform: uppercase; }
    h1 { margin: 12px 0 8px; font-size: 28px; }
    .intro { color: #657184; margin-bottom: 24px; line-height: 1.5; }
    label { display: block; font-weight: 600; margin: 16px 0 7px; font-size: 14px; }
    input, select { width: 100%; padding: 12px 13px; border: 1px solid #d6deea; border-radius: 8px; font-size: 15px; background: #fff; }
    input:focus, select:focus { outline: 2px solid #8bd5e8; border-color: #1685a5; }
    button { margin-top: 24px; width: 100%; border: 0; border-radius: 8px; padding: 14px;
      background: #087f9e; color: white; font-size: 16px; font-weight: 700; cursor: pointer; }
    button:hover { background: #066780; }
    .note { margin-top: 18px; text-align: center; color: #7b8798; font-size: 12px; }
    #message { display: none; margin-top: 18px; padding: 12px; border-radius: 8px; background: #e8f8ee; color: #176b3b; }
    @media (max-width: 520px) { .card { padding: 24px 20px; } h1 { font-size: 23px; } }
  </style>
</head>
<body>
  <main class="card">
    <div class="brand">DevOps Learning Hub</div>
    <h1>Create your learner profile</h1>
    <p class="intro">Register your interest in practical DevOps training. Complete the details below to get started.</p>
    <form id="registrationForm">
      <label for="fullName">Full name</label>
      <input type="text" id="fullName" name="fullName" placeholder="Your full name" minlength="2" required>

      <label for="email">Email address</label>
      <input type="email" id="email" name="email" placeholder="you@example.com" required>

      <label for="phone">Mobile number</label>
      <input type="tel" id="phone" name="phone" placeholder="10-digit mobile number" pattern="[0-9]{10}" title="Enter 10 digits" required>

      <label for="course">Learning track</label>
      <select id="course" name="course" required>
        <option value="" disabled selected>Select a learning track</option>
        <option>Linux & Networking</option>
        <option>AWS Cloud Fundamentals</option>
        <option>Docker & Kubernetes</option>
        <option>Jenkins CI/CD</option>
      </select>

      <label for="password">Create password</label>
      <input type="password" id="password" name="password" placeholder="At least 8 characters" minlength="8" required>

      <button type="submit">Submit registration</button>
    </form>
    <div id="message" role="status"></div>
    <p class="note">Demo portal · Registration details are not stored on a server.</p>
  </main>
  <script>
    document.getElementById('registrationForm').addEventListener('submit', function (event) {
      event.preventDefault();
      const name = document.getElementById('fullName').value.trim();
      const message = document.getElementById('message');
      message.textContent = 'Thanks, ' + name + '! Your demo form was validated successfully.';
      message.style.display = 'block';
    });
  </script>
</body>
</html>
