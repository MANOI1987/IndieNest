//
//  RegisterView.swift
//  IndieNest
//
//  หน้าสมัครสมาชิก: Username, Email, Password และเลือกบทบาท Player / Developer
//  สมัครสำเร็จแล้วจะล็อกอินให้อัตโนมัติ
//

import SwiftUI

struct RegisterView: View {
    @Environment(AuthManager.self) private var auth

    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var role = "player"
    @State private var errorMessage = ""

    var body: some View {
        Form {
            Section("ข้อมูลบัญชี") {
                TextField("Username", text: $username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Email", text: $email)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField("Password", text: $password)
                SecureField("ยืนยัน Password", text: $confirmPassword)
            }

            Section("คุณคือ") {
                Picker("บทบาท", selection: $role) {
                    Text("🎮 Player").tag("player")
                    Text("🛠 Developer").tag("developer")
                }
                .pickerStyle(.segmented)

                // อธิบายความต่างของสองบทบาท
                Text(role == "player"
                     ? "เล่นเกม เขียนรีวิว และบันทึกเกมที่ชอบ"
                     : "โพสต์เกมของตัวเองจาก itch.io ได้ด้วย")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            if !errorMessage.isEmpty {
                Section {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }

            Section {
                Button("สมัครสมาชิก") {
                    errorMessage = auth.register(username: username, email: email,
                                                 password: password,
                                                 confirmPassword: confirmPassword,
                                                 role: role) ?? ""
                }
                .bold()
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("สมัครสมาชิก")
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
    .environment(AuthManager())
}
