import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';
// ignore: camel_case_types
class sendstudentEmail{

      void sendcredentials(String email, String password) async {
    print("Hello1");
    final smtpServer = gmail("chandpreet88@gmail.com","pcpqlaauzjzcwbpd");

    final message = Message()
    ..from = const Address("chandpreet88@gmail.com", 'Credentials')
    ..recipients.add(email)
    ..subject = "Welcome To Edu Mosaic"
   ..html = '''
        <html>
          <head>
            <style>
              body {
                font-family: Arial, sans-serif;
                background-color: #f4f4f4;
                margin: 0;
                padding: 0;
              }
              .container {
                max-width: 500px;
                margin: 20px auto;
                padding: 20px;
                background-color: #fff;
                border-radius: 10px;
                box-shadow: 0 0 10px rgba(0,0,0,0.1);
              }
              h1 {
                color: #3498db;
              }
              .content {
                padding: 20px;
              }
              p {
                color: #333;
              }
              .footer {
                margin-top: 20px;
                text-align: center;
                color: #777;
              }
            </style>
          </head>
          <body>
            <div class="container">
              <h1>Hello!</h1>
              <div class="content">
                <p>Here are your Student login credentials for our app:</p>
                <p><strong>Email:</strong> $email</p>
                <p><strong>Password:</strong> $password</p>
              </div>
              <div class="footer">
                <p>&copy; ${DateTime.now().year} Edu Mosaic</p>
              </div>
            </div>
          </body>
        </html>
      ''';

   try{
    await send(message, smtpServer);
    print("Email Send");
   }

   catch(e)
   {
    print(e);
   }
  }
}