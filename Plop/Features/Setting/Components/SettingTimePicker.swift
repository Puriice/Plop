//
//  SettingTimePicker.swift
//  Plop
//
//  Created by Purinutt Amartayavis on 29/11/2569 BE.
//

import SwiftUI

struct SettingTimePicker: View {
    @Binding var time: Date
    @State var isPresented = false
    
    init(time: Binding<Date>) {
        self._time = time
    }
    
    var body: some View {
        let hour = time.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)))
        let minute = time.formatted(.dateTime.minute(.twoDigits))
        
        SettingItemLayout(style: .none) {
            HStack {
                Text("Remind at")
                    .textStyle(.settingTitle)
                Spacer()
                Button {
                    isPresented = true
                } label: {
                    HStack {
                        Text(hour)
                            .textStyle(.stepperValue)
                            .fixedSize()
                        Text(":")
                            .textStyle(.stepperValue)
                            .fixedSize()
                        Text(minute)
                            .textStyle(.stepperValue)
                            .fixedSize()
                    }
                    .containerRelativeFrame(.horizontal) { width, _ in
                        width / 2.5
                    }
                    .contentShape(.rect)
                    .padding(.vertical, Theme.Spacing.tight)
                    .background(Theme.Colors.surfaceMuted)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.stepper))
                }
                .buttonStyle(.plain)
                .frame(height: Theme.Size.segmentHeight)

                .sheet(isPresented: $isPresented) {
                    VStack {
                        Text("Please remind me at")
                            .textStyle(.groupHeader)
                        DatePicker("Remind me at", selection: $time, displayedComponents: .hourAndMinute)
                            .datePickerStyle(.wheel)
                            .labelsHidden()
                    }
                    .padding(.top, Theme.Spacing.rowV)
                    .presentationDetents([.height(260)])
                }
            }
        }
    }
}

#Preview {
    @Previewable @State var time = Date.now
    SettingTimePicker(time: $time)
        .padding()
}
