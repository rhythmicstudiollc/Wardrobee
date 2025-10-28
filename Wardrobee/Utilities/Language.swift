//
//  Language.swift
//  CommonProject
//
//  Created by Dimpal Gabani on 25/03/22.
//

import Foundation
import UIKit

extension Utility {
    
    class func setUserLanguage(){
        let selectedLang = Utility.getSaveLanguage() ?? Language.ENGLISH.rawValue
        Utility.setLanguage(langStr: selectedLang)
    }
    
    class func getSaveLanguage() -> String? {
        if let language = UserDefaults.standard.value(forKey: SELECTED_LANG) as? String {
            return language
        } else {
            return Language.ENGLISH.rawValue
        }
    }
    
    class func saveLanguageCode(languageCode: String) {
        UserDefaults.standard.setValue(languageCode, forKey: SELECTED_LANG)
    }
    
    class func setLanguage(langStr:String){
        let defaults = UserDefaults.standard
        defaults.set([langStr], forKey: "AppleLanguages")
        defaults.synchronize()
        Bundle.setLanguage(langStr)
    }
    
    class func setLocalizedValuesforView(parentview: UIView ,isSubViews : Bool){
        if parentview is UILabel {
            let label = parentview as! UILabel
            let titleLabel = label.text
            if titleLabel != nil {
                label.text = self.getLocalizedString(value: titleLabel!)
            }
        }
        else if parentview is UIButton {
            let button = parentview as! UIButton
            let titleLabel = button.title(for:.normal)
            if titleLabel != nil {
                button.setTitle(self.getLocalizedString(value: titleLabel!), for: .normal)
            }
        }
        else if parentview is UITextField {
            let textfield = parentview as! UITextField
            let titleLabel = textfield.text!
            if(titleLabel == "")
            {
                let placeholdetText = textfield.placeholder
                if(placeholdetText != nil)
                {
                    textfield.placeholder = self.getLocalizedString(value:placeholdetText!)
                }
                
                return
            }
            textfield.text = self.getLocalizedString(value:titleLabel)
        }
        else if parentview is UITextView {
            let textview = parentview as! UITextView
            let titleLabel = textview.text!
            textview.text = self.getLocalizedString(value:titleLabel)
        }
        else if parentview is UISegmentedControl {
            let segmentControl = parentview as! UISegmentedControl
            if segmentControl.numberOfSegments == 2 {
                if let firstTitle = segmentControl.titleForSegment(at: 0) {
                    segmentControl.setTitle(self.getLocalizedString(value:firstTitle), forSegmentAt: 0)
                }
                if let secondTitle = segmentControl.titleForSegment(at: 1){
                    segmentControl.setTitle(self.getLocalizedString(value:secondTitle), forSegmentAt: 1)
                }
            }
            
        }
        if(isSubViews)
        {
            for view in parentview.subviews {
                self.setLocalizedValuesforView(parentview:view, isSubViews: true)
            }
        }
    }
    
    class func getLocalizedString(value: String) -> String{
        var str = ""
        let language = self.getCurrentLanguage()
//        let path = Bundle.main.path(forResource: "en", ofType: "lproj") //language
        let path = Bundle.main.path(forResource: language, ofType: "lproj")
        if(path != nil)
        {
            let languageBundle = Bundle(path:path!)
            str = NSLocalizedString(value, tableName: nil, bundle: languageBundle!, value: value, comment: "")
        }
        return str
    }
    
    class func getCurrentLanguage() -> String{
        let userdef = UserDefaults.standard
        let langArray = userdef.object(forKey: "AppleLanguages") as! NSArray
        let current = langArray.firstObject as! String
        return current
    }
}

extension Bundle {
    
    class func setLanguage(_ language: String) {
        
        defer {
            
            object_setClass(Bundle.main, AnyLanguageBundle.self)
        }
        
        objc_setAssociatedObject(Bundle.main, &bundleKey,    Bundle.main.path(forResource: language, ofType: "lproj"), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}

var bundleKey: UInt8 = 0
class AnyLanguageBundle: Bundle {
    
    override func localizedString(forKey key: String,
                                  value: String?,
                                  table tableName: String?) -> String {
        
        guard let path = objc_getAssociatedObject(self, &bundleKey) as? String,
              let bundle = Bundle(path: path) else {
            
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
        
        return bundle.localizedString(forKey: key, value: value, table: tableName)
    }
}
