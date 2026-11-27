#include "Utilities/ofxHorizontalPanel.h"
//#include "ofxPanel.h"
//#include "ofxSliderGroup.h"
//#include "ofGraphics.h"
//#include "ofxLabel.h"
//#include "ofxInputField.h"

//using std::string;
//using std::vector;
//
//float ofxGuiGroup::elementSpacing = 1;
//float ofxGuiGroup::groupSpacing = 1;
//float ofxGuiGroup::childrenLeftIndent = 4;
//float ofxGuiGroup::childrenRightIndent = 0;

//ofxGuiGroup::ofxGuiGroup(){
//	minimized = false;
//	headerRect.height = defaultHeight;
//	bGuiActive = false;
//}
//
//ofxGuiGroup::ofxGuiGroup(const ofParameterGroup & parameters, const of::filesystem::path & filename, float x, float y){
//	minimized = false;
//	parent = nullptr;
//	setup(parameters, filename, x, y);
//}

void ofxHorizontalPanel::updateChild ( ofxBaseGui* child, const float& x, const float& y, const float& width, bool bUpdateWidth )
{
	if ( child )
	{
		if ( bUpdateWidth )
		{
			child->setShapeNoNotification ( x, y, width, child->getHeight ( ) );
		}
		else
		{
			child->setPosition ( x, y );
		}
		auto c = dynamic_cast<ofxHorizontalPanel*>(child);
		if ( c )
		{
			c->updateChildrenPositions ( bUpdateWidth );
		}
	}
}

void ofxHorizontalPanel::updateChildrenPositions ( bool bUpdateWidth )
{
	if ( !bHeaderEnabled && minimized )
	{
		b.height = 0;
		return;
	}

	b.height = (bHeaderEnabled ? defaultHeight : 0);
	headerRect.set ( b.x, b.y, b.width, defaultHeight );
	//headerRect.set ( b.x, b.y, b.width, b.height );

	if ( parent )
	{
		headerRect.y += elementSpacing + groupSpacing;
		b.height += elementSpacing + groupSpacing;
	}

	if ( !minimized )
	{
		float y = b.getMaxY ( );
		float x = b.x;
		float w = b.width;

		if ( parent )
		{
			x += childrenLeftIndent;
			w -= childrenLeftIndent + childrenRightIndent;
		}

		float maxChildHeight = 0.0f;

		for ( auto c : collection )
		{
			updateChild ( c, x, y, c->getWidth ( ), bUpdateWidth );

			x += c->getWidth ( ) + elementSpacing;
			maxChildHeight = std::max ( maxChildHeight, c->getHeight ( ) );
		}

		b.height = (y - b.y) + maxChildHeight;

		//b.height = maxChildHeight;
		//b.width = 
		//headerRect.set ( b.x, b.y, b.width, b.height );
	}
}