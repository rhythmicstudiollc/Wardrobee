//
//  ShowMyLookListViewModel.swift
//  Wardrobee
//
//  Created by Hardik Gajera on 10/10/25.
//

import Foundation

class ShowMyLookListViewModel: ObservableObject {

    @Published var shoppingFilterResult: [AIStylistProductResponse]?
    @Published var isLoading: Bool = true
    @Published var isAnimatingBottomLoader: Bool = false
    @Published var resetScrollTrigger: Bool = false
    @Published var scrollToTopTrigger: UUID = UUID()
    var count = 0
    var hasMorePage = false
    var noMoreData = false
    
    func aiStylist(url:String,parameters:[String : Any],completion: @escaping () -> Void,failure: @escaping () -> Void){
        if Utility.isInternetAvailable(){
            InspoService.shared.aiStylist(url: url, parameters: parameters) { statusCode, response in
                self.hasMorePage = false
                self.isLoading = false
                if let res = response?.aiStylistResponse{
                    if res.shoppingFilterResult?.isEmpty == false{
                        self.noMoreData = false
                        if self.count == 0{
                            // Trigger scroll to top BEFORE setting new data
                            self.scrollToTopTrigger = UUID()
                            self.shoppingFilterResult = res.shoppingFilterResult
                        }else{
                            if let newItems = res.shoppingFilterResult {
                                if self.shoppingFilterResult == nil {
                                    self.shoppingFilterResult = newItems
                                } else {
                                    self.shoppingFilterResult?.append(contentsOf: newItems)
                                }
                            }
                        }
                    }else{
                        self.noMoreData = true
                    }
                    self.count = res.count ?? 0
                }
                self.isAnimatingBottomLoader = false
                completion()
            } failure: { error in
                self.isLoading = false
                failure()
                print(error)
                Utility.showAlert(message: error, style: .warning)
            }
        }else{
            Utility.showNoInternetConnectionAlertDialog()
        }
    }
}
