//
//  StillnessVideoView.swift
//  StillHeart
//
//  Created by Nar Rasaily on 3/28/26.
//

import SwiftUI
import WebKit
struct StillnessVideoView: View {
    
    let myVideoID = "d5icIPF7pks"
    var body: some View {
        VStack {
            Text("Inner Body Meditaion")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding()
                .background(Color.black.opacity(0.5))
                .cornerRadius(20)
                .padding()
                .navigationBarTitle("Stillness Video")
                .navigationBarTitleDisplayMode(.inline)
            
            YouTubeEmbedView(videoID: myVideoID)
                .frame(height:300)
                .cornerRadius(8)
                .padding()
        }
    }
}
             

#Preview {
    StillnessVideoView()
}
