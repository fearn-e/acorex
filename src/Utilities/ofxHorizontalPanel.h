#pragma once

#include <ofxGuiGroup.h>

class ofxHorizontalPanel : public ofxGuiGroup {
//public:
	//ofxGuiGroup();
	//ofxGuiGroup(const ofParameterGroup & parameters, const of::filesystem::path & filename = "settings.xml", float x = 10, float y = 10);
	//virtual ~ofxGuiGroup() {
	//}

public:
	void updateChildrenPositions ( bool bUpdateWidth = false ) override;
	void updateChild ( ofxBaseGui* child, const float& x, const float& y, const float& width, bool bUpdateWidth = false );
};