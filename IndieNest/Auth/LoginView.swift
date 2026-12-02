//
//  LoginView.swift
//  IndieNest
//
//  หน้า Login: กรอก Email หรือ Username + Password
//  บัญชีทดสอบ: player1 / test1234  หรือ  dev1 / test1234
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthManager.self) private var auth

    @State private var username = ""
    @State private var password = ""
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Spacer()

                // โลโก้ + ชื่อแอป
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(.purple)
                Text("IndieNest")
                    .font(.largeTitle)
                    .bold()
                Text("ค้นหาและรีวิวเกม Indie จาก itch.io")
                    .foregroundStyle(.secondary)

                // ช่องกรอก
                VStack(spacing: 12) {
                    TextField("Email หรือ Username", text: $username)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    SecureField("Password", text: $password)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // ข้อความ error (โชว์เฉพาะตอนมี error)
                if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }

                // ปุ่ม Login
                Button {
                    errorMessage = auth.login(usernameOrEmail: username, password: password) ?? ""
                } label: {
                    Text("เข้าสู่ระบบ")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.purple)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                // ไปหน้าสมัครสมาชิก
                NavigationLink("ยังไม่มีบัญชี? สมัครสมาชิก") {
                    RegisterView()
                }

                Spacer()

                Text("ทดสอบ: player1 / test1234")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
        }
    }
}

#Preview {
    LoginView()
        .environment(AuthManager())
}
