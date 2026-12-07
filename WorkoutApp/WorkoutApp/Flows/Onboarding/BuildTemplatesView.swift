//
//  BuildTemplatesView.swift
//  WorkoutApp
//
//  Created by Raul Pele on 13.06.2023.
//

import SwiftUI

struct BuildTemplatesView: View {
    var body: some View {
        VStack(spacing: 60) {
            Spacer()
            Text("Define your own workouts!")
                .appFont(.largeTitle)
                .foregroundStyle(Color.textPrimary)
                .multilineTextAlignment(.center)
            
                Image("template-builder-view")
                    .resizable()
                    .scaledToFit()
                    .cornerRadius(15)
                    .shadow(color: Color.shadow, radius: 8)
                    .frame(maxWidth: 250)
            Spacer()
            Spacer()
        }
        .padding(.vertical, 20)
        .padding(.bottom, 20)
        .padding(.horizontal, 30)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .background(Color.appBackground)    }
}

struct BuildTemplatesView_Previews: PreviewProvider {
    static var previews: some View {
        BuildTemplatesView()
    }
}
