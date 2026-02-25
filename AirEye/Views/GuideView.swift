//
//  GuideView.swift
//  AirEye
//
//  Created by Patato on 14/1/26.
//

import SwiftUI

struct GuideView: View {
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Capturing Tips")
        .headingStyle()

      ScrollView {
        VStack(alignment: .leading, spacing: 24) {
          // IDEAL CONDITIONS SECTION
          VStack(alignment: .leading, spacing: 12) {
            Text("✓ Ideal Conditions")
              .font(.system(.headline, design: .default))
              .foregroundColor(.green)

            Text("What you should aim for")
              .font(.system(.subheadline, design: .default))
              .foregroundColor(.gray)

            Image("Ideal")
              .resizable()
              .frame(maxWidth: .infinity)
              .aspectRatio(contentMode: .fit)
              .cornerRadius(8)

            VStack(alignment: .leading, spacing: 8) {
              HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                  .foregroundColor(.green)
                Text("Clear skyline with distinct horizon")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                  .foregroundColor(.green)
                Text("Captured from a high vantage point")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                  .foregroundColor(.green)
                Text("Minimal obstructions or pollution")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                  .foregroundColor(.green)
                Text("Daytime with good lighting")
                  .font(.system(.body, design: .default))
              }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(8)
          }
          .padding(16)
          .background(Color(.systemBackground))
          .cornerRadius(12)
          .overlay(
            RoundedRectangle(cornerRadius: 12)
              .stroke(Color.green.opacity(0.2), lineWidth: 1)
          )

          // NOT IDEAL CONDITIONS SECTION
          VStack(alignment: .leading, spacing: 12) {
            Text("✗ Not Ideal Conditions")
              .font(.system(.headline, design: .default))
              .foregroundColor(.red)

            Text("Avoid these scenarios for best results")
              .font(.system(.subheadline, design: .default))
              .foregroundColor(.gray)

            Image("NotIdeal")
              .resizable()
              .frame(maxWidth: .infinity)
              .frame(height: 200)
              .aspectRatio(contentMode: .fill)
              .cornerRadius(8)

            VStack(alignment: .leading, spacing: 8) {
              HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill")
                  .foregroundColor(.red)
                Text("Heavy clouds or haze")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill")
                  .foregroundColor(.red)
                Text("Ground-level or low angle shots")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill")
                  .foregroundColor(.red)
                Text("Visible buildings or obstacles blocking view")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill")
                  .foregroundColor(.red)
                Text("Poor lighting or dusk/dawn conditions")
                  .font(.system(.body, design: .default))
              }

              HStack(spacing: 8) {
                Image(systemName: "xmark.circle.fill")
                  .foregroundColor(.red)
                Text("Wet lens or camera reflections")
                  .font(.system(.body, design: .default))
              }
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(8)
          }
          .padding(16)
          .background(Color(.systemBackground))
          .cornerRadius(12)
          .overlay(
            RoundedRectangle(cornerRadius: 12)
              .stroke(Color.red.opacity(0.2), lineWidth: 1)
          )

          // TIPS SECTION
          VStack(alignment: .leading, spacing: 12) {
            Text("💡 Pro Tips")
              .font(.system(.headline, design: .default))
              .foregroundColor(.blue)

            VStack(alignment: .leading, spacing: 8) {
              Text("• Take multiple photos at different times and locations for better accuracy")
                .font(.system(.body, design: .default))

              Text("• Use your device's portrait mode for better depth perception")
                .font(.system(.body, design: .default))

              Text("• Ensure the camera lens is clean before capturing")
                .font(.system(.body, design: .default))

              Text("• Morning or afternoon photos typically provide clearer skies")
                .font(.system(.body, design: .default))
            }
            .padding(12)
            .background(Color(.systemGray6))
            .cornerRadius(8)
          }
          .padding(16)
          .background(Color(.systemBackground))
          .cornerRadius(12)
          .overlay(
            RoundedRectangle(cornerRadius: 12)
              .stroke(Color.blue.opacity(0.2), lineWidth: 1)
          )
        }
      }

    }.fullFrameStyle()
      .padding()
  }
}

#Preview {
  GuideView()
}
