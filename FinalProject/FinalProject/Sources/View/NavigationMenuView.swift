//
//  NavigationMenuView.swift
//  FinalProject
//
//  Created by Mykola Zabrotskyi on 19.11.2025.
//

import SwiftUI

struct NavigationMenuView: View {
    
    @ObservedObject var navigationMenuViewModel: NavigationMenuViewModel

    var body: some View {
        HStack {
            Spacer()
            Button {
                navigationMenuViewModel.currentView = 1
            } label: {
                Image(systemName: navigationMenuViewModel.homeImage)
                    .foregroundStyle(navigationMenuViewModel.homeImageColor.opacity(0.8))
                    .font(.system(size: 70))
            }
            Spacer()

            Button {
                navigationMenuViewModel.currentView = 2
            } label: {
                Image(systemName: navigationMenuViewModel.messageImage)
                    .foregroundStyle(navigationMenuViewModel.messageImageColor.opacity(0.8))
                    .font(.system(size: 70))
            }
            Spacer()

            Button {
                navigationMenuViewModel.currentView = 3
            } label: {
                Image(systemName: navigationMenuViewModel.gearshapeImage)
                    .foregroundStyle(navigationMenuViewModel.gearshapeImageColor.opacity(0.8))
                    .font(.system(size: 70))
            }
            Spacer()
        } // HStack
        .frame(height: 125)
        .background(
            RoundedRectangle(cornerRadius: 100)
                .foregroundStyle(.white)
        )
    }
}

#Preview {
    NavigationMenuView(navigationMenuViewModel: NavigationMenuViewModel(currentView: 1))
        .border(Color.black)
}

